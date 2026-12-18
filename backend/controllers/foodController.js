const { getCollection } = require("../config/db");
const { calculateFromPer100g, round1 } = require("../services/nutritionMath");

const OPEN_FOOD_FACTS_API_URL =
  process.env.OPEN_FOOD_FACTS_API_URL || "https://world.openfoodfacts.org/api/v2/product";

function normalizeQuery(str) {
  return String(str || "")
    .toLowerCase()
    .replace(/['’`]/g, "")
    .replace(/[^a-z0-9\s]/g, " ")
    .replace(/\s+/g, " ")
    .trim();
}

/**
 * Parse a scanned barcode or QR payload safely.
 * Never opens arbitrary URLs; only extracts recognized product IDs or numeric barcodes.
 */
function parseScanCode(rawInput) {
  const raw = String(rawInput || "").trim();
  if (!raw) return { type: "invalid", value: null };

  // Pure numeric barcode (EAN-8, UPC-E, UPC-A, EAN-13, GTIN-14)
  if (/^\d{8,14}$/.test(raw)) {
    return { type: "barcode", value: raw };
  }

  // LiftLog recognized QR format: liftlog:product:<productId> or liftlog:barcode:<code>
  const liftlogProd = raw.match(/^liftlog:product:([a-zA-Z0-9_-]{2,64})$/i);
  if (liftlogProd) {
    return { type: "productId", value: liftlogProd[1] };
  }
  const liftlogBar = raw.match(/^liftlog:barcode:(\d{8,14})$/i);
  if (liftlogBar) {
    return { type: "barcode", value: liftlogBar[1] };
  }

  // Recognized Open Food Facts product URL (extract barcode only, do not blindly fetch URL)
  const offUrl = raw.match(/openfoodfacts\.org\/product\/(\d{8,14})/i);
  if (offUrl) {
    return { type: "barcode", value: offUrl[1] };
  }

  // Recognized JSON QR payload: {"productId":"..."} or {"barcode":"..."}
  if (raw.startsWith("{") && raw.endsWith("}")) {
    try {
      const parsed = JSON.parse(raw);
      if (parsed.barcode && /^\d{8,14}$/.test(String(parsed.barcode))) {
        return { type: "barcode", value: String(parsed.barcode) };
      }
      if (parsed.productId && /^[a-zA-Z0-9_-]{2,64}$/.test(String(parsed.productId))) {
        return { type: "productId", value: String(parsed.productId) };
      }
    } catch (_) {
      // Fall through to unrecognized
    }
  }

  return { type: "unknown", value: raw };
}

/**
 * Query Open Food Facts API v2 for a barcode and normalize into LiftLog's food_products schema.
 */
async function fetchFromOpenFoodFacts(barcode) {
  try {
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 5000);
    const url = `${OPEN_FOOD_FACTS_API_URL}/${encodeURIComponent(barcode)}.json`;
    const response = await fetch(url, {
      headers: { "User-Agent": "LiftLog-FitnessTracker/1.0" },
      signal: controller.signal
    });
    clearTimeout(timeout);

    if (!response.ok) return null;
    const json = await response.json();
    if (!json || json.status !== 1 || !json.product) return null;

    const p = json.product;
    const rawName = (p.product_name || p.product_name_en || "").trim();
    if (!rawName) return null;

    const nut = p.nutriments || {};
    const kcal100 = Number(nut["energy-kcal_100g"] ?? nut["energy-kcal"]) || 0;
    const protein100 = Number(nut["proteins_100g"] ?? nut["proteins"]) || 0;
    const carbs100 = Number(nut["carbohydrates_100g"] ?? nut["carbohydrates"]) || 0;
    const fat100 = Number(nut["fat_100g"] ?? nut["fat"]) || 0;

    if (kcal100 === 0 && protein100 === 0 && carbs100 === 0 && fat100 === 0) {
      return null;
    }

    const servingQty = Number(p.serving_quantity) || 100;
    const per100g = {
      calories: Math.round(kcal100),
      protein: round1(protein100),
      carbohydrates: round1(carbs100),
      fat: round1(fat100)
    };
    const perServing = calculateFromPer100g(per100g, servingQty);

    const productDoc = {
      productId: `off_${barcode}`,
      productName: rawName,
      brand: (p.brands || "Unknown Brand").split(",")[0].trim(),
      barcode,
      category: (p.categories_tags && p.categories_tags[0]
        ? p.categories_tags[0].replace(/^en:/, "").replace(/-/g, " ")
        : "Packaged Food"),
      servingSizeGrams: servingQty,
      servingSizeLabel: p.serving_size || `${servingQty}g`,
      nutritionBasis: "per_100g",
      per100g,
      perServing,
      calories: perServing.calories,
      protein: perServing.protein,
      carbohydrates: perServing.carbohydrates,
      fat: perServing.fat,
      price: null,
      currency: "PKR",
      priceSource: null,
      priceLastUpdated: null,
      image: p.image_front_small_url || p.image_url || null,
      source: "Open Food Facts",
      lastUpdated: new Date()
    };

    return productDoc;
  } catch (err) {
    console.warn("Open Food Facts lookup skipped/failed:", err.message);
    return null;
  }
}

// GET /api/v1/foods/search?q=...&category=...&limit=...
exports.searchFoods = async (req, res) => {
  try {
    const rawQ = req.query.q || "";
    const category = req.query.category || "";
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 25, 1), 60);

    const normalized = normalizeQuery(rawQ);
    const col = getCollection("food_products");

    const baseFilter = {};
    if (category && category !== "All") {
      baseFilter.category = category;
    }

    if (!normalized) {
      const items = await col
        .find(baseFilter, { projection: { _id: 0 } })
        .sort({ productName: 1 })
        .limit(limit)
        .toArray();
      return res.json({ success: true, count: items.length, data: items });
    }

    // Check if query is a barcode directly
    if (/^\d{8,14}$/.test(normalized)) {
      const byCode = await col.findOne({ barcode: normalized }, { projection: { _id: 0 } });
      return res.json({
        success: true,
        count: byCode ? 1 : 0,
        data: byCode ? [byCode] : []
      });
    }

    const tokens = normalized.split(" ").filter((t) => t.length >= 2);
    if (tokens.length === 0) {
      return res.json({ success: true, count: 0, data: [] });
    }

    // Fetch candidate documents matching at least one token in name, brand, or keywords
    const escapedTokens = tokens.map((t) => t.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"));
    const regexConditions = escapedTokens.map((t) => ({
      $or: [
        { productName: { $regex: t, $options: "i" } },
        { brand: { $regex: t, $options: "i" } },
        { searchKeywords: { $regex: t, $options: "i" } }
      ]
    }));

    // Require ALL tokens for multi-word queries first; if empty, relax to >= 60% tokens so
    // we don't return unrelated products just because they share a generic word like "burger".
    let candidates = await col
      .find({ ...baseFilter, $and: regexConditions }, { projection: { _id: 0 } })
      .limit(50)
      .toArray();

    if (candidates.length === 0 && tokens.length > 1) {
      const broad = await col
        .find({ ...baseFilter, $or: regexConditions }, { projection: { _id: 0 } })
        .limit(50)
        .toArray();

      const minTokenMatches = Math.ceil(tokens.length * 0.6);
      candidates = broad.filter((item) => {
        const hay = normalizeQuery(
          `${item.productName} ${item.brand} ${(item.searchKeywords || []).join(" ")}`
        );
        const matches = tokens.filter((t) => hay.includes(t)).length;
        return matches >= minTokenMatches;
      });
    }

    // Rank candidates by relevance
    const scored = candidates
      .map((item) => {
        const nameNorm = normalizeQuery(item.productName);
        const brandNorm = normalizeQuery(item.brand);
        const fullNorm = `${brandNorm} ${nameNorm}`;
        let score = 0;

        if (nameNorm === normalized || fullNorm === normalized) score += 100;
        if (nameNorm.startsWith(normalized)) score += 60;
        if (fullNorm.includes(normalized)) score += 45;

        for (const t of tokens) {
          if (nameNorm.includes(t)) score += 15;
          else if (brandNorm.includes(t)) score += 12;
          else if ((item.searchKeywords || []).some((k) => normalizeQuery(k).includes(t))) {
            score += 8;
          }
        }
        return { item, score };
      })
      .sort((a, b) => b.score - a.score)
      .slice(0, limit)
      .map((entry) => entry.item);

    res.json({ success: true, count: scored.length, data: scored });
  } catch (error) {
    console.error("searchFoods error:", error);
    res.status(500).json({ success: false, message: "Failed to search food catalog." });
  }
};

// GET /api/v1/foods/categories
exports.getCategories = async (req, res) => {
  try {
    const pipeline = [
      { $group: { _id: "$category", count: { $sum: 1 } } },
      { $sort: { count: -1 } },
      { $project: { _id: 0, category: "$_id", count: 1 } }
    ];
    const categories = await getCollection("food_products").aggregate(pipeline).toArray();
    res.json({ success: true, data: categories });
  } catch (error) {
    console.error("getCategories error:", error);
    res.status(500).json({ success: false, message: "Failed to load food categories." });
  }
};

// GET /api/v1/foods/barcode/:code (supports barcode and recognized QR payloads)
exports.getFoodByBarcode = async (req, res) => {
  try {
    const rawCode = req.params.code || req.query.code || "";
    const parsed = parseScanCode(rawCode);

    if (parsed.type === "invalid" || parsed.type === "unknown") {
      return res.status(404).json({
        success: false,
        notFound: true,
        message: "Product not found. Would you like to search manually?"
      });
    }

    const col = getCollection("food_products");
    let product = null;

    if (parsed.type === "productId") {
      product = await col.findOne({ productId: parsed.value }, { projection: { _id: 0 } });
    } else if (parsed.type === "barcode") {
      product = await col.findOne({ barcode: parsed.value }, { projection: { _id: 0 } });

      // Fallback to Open Food Facts API if not in local MongoDB catalog
      if (!product) {
        const externalProduct = await fetchFromOpenFoodFacts(parsed.value);
        if (externalProduct) {
          await col.updateOne(
            { barcode: parsed.value },
            { $setOnInsert: externalProduct },
            { upsert: true }
          );
          product = externalProduct;
        }
      }
    }

    if (!product) {
      return res.status(404).json({
        success: false,
        notFound: true,
        scannedCode: parsed.value,
        message: "Product not found. Would you like to search manually?"
      });
    }

    res.json({ success: true, data: product });
  } catch (error) {
    console.error("getFoodByBarcode error:", error);
    res.status(500).json({ success: false, message: "Failed to look up scanned product." });
  }
};

// GET /api/v1/foods/:productId
exports.getFoodById = async (req, res) => {
  try {
    const product = await getCollection("food_products").findOne(
      { productId: req.params.productId },
      { projection: { _id: 0 } }
    );
    if (!product) {
      return res.status(404).json({ success: false, message: "Food product not found." });
    }
    res.json({ success: true, data: product });
  } catch (error) {
    console.error("getFoodById error:", error);
    res.status(500).json({ success: false, message: "Failed to load food product." });
  }
};

// POST /api/v1/foods - Add a custom product to food_products catalog
exports.createCustomFood = async (req, res) => {
  try {
    const {
      productName,
      brand,
      barcode,
      category,
      servingSizeGrams,
      servingSizeLabel,
      calories,
      protein,
      carbohydrates,
      fat
    } = req.body;

    if (!productName || String(productName).trim().length < 2) {
      return res.status(400).json({ success: false, message: "Product name is required." });
    }

    const grams = Math.max(Number(servingSizeGrams) || 100, 1);
    const perServing = {
      calories: Math.max(Math.round(Number(calories) || 0), 0),
      protein: Math.max(round1(protein), 0),
      carbohydrates: Math.max(round1(carbohydrates), 0),
      fat: Math.max(round1(fat), 0)
    };
    const scaleTo100 = 100 / grams;
    const per100g = {
      calories: Math.round(perServing.calories * scaleTo100),
      protein: round1(perServing.protein * scaleTo100),
      carbohydrates: round1(perServing.carbohydrates * scaleTo100),
      fat: round1(perServing.fat * scaleTo100)
    };

    const doc = {
      productId: `custom_${Date.now()}`,
      productName: String(productName).trim(),
      brand: brand ? String(brand).trim() : "Custom Entry",
      barcode: barcode && /^\d{8,14}$/.test(String(barcode).trim()) ? String(barcode).trim() : null,
      category: category || "Custom",
      servingSizeGrams: grams,
      servingSizeLabel: servingSizeLabel || `${grams}g`,
      nutritionBasis: "per_serving",
      per100g,
      perServing,
      calories: perServing.calories,
      protein: perServing.protein,
      carbohydrates: perServing.carbohydrates,
      fat: perServing.fat,
      price: null,
      currency: "PKR",
      priceSource: null,
      priceLastUpdated: null,
      image: null,
      source: "User Custom Entry",
      createdBy: req.user ? req.user.userId : "user",
      searchKeywords: normalizeQuery(`${productName} ${brand || ""}`).split(" "),
      lastUpdated: new Date()
    };

    await getCollection("food_products").insertOne(doc);
    const { _id, ...safeDoc } = doc;
    res.status(201).json({
      success: true,
      message: "Custom food saved to catalog.",
      data: safeDoc
    });
  } catch (error) {
    console.error("createCustomFood error:", error);
    res.status(500).json({ success: false, message: "Failed to save custom food." });
  }
};
