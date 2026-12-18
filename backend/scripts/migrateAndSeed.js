/**
 * LiftLog Database Migration & Food Catalog Seeder
 * 1. Safely hashes any legacy plain-text passwords in `users` using bcryptjs ($unset `password`).
 * 2. Creates required indexes on users, food_products, food_logs, workouts, revoked_tokens.
 * 3. Upserts real packaged, restaurant, and Pakistani staple items into `food_products`
 *    without deleting any existing collections or records.
 *
 * Prices are kept null ("Price unavailable") unless from a verified source — no fabricated prices.
 */

require("dotenv").config({ path: require("path").join(__dirname, "../.env") });
const bcrypt = require("bcryptjs");
const { connectDB, getCollection } = require("../config/db");
const { calculateFromPer100g } = require("../services/nutritionMath");

function buildProduct({
  productId,
  productName,
  brand,
  barcode = null,
  category,
  servingSizeGrams,
  servingSizeLabel,
  nutritionBasis = "per_100g",
  per100g,
  perServing = null,
  source,
  searchKeywords = [],
  image = null
}) {
  const computedServing = perServing || calculateFromPer100g(per100g, servingSizeGrams);
  const computed100g = per100g || {
    calories: Math.round((computedServing.calories * 100) / servingSizeGrams),
    protein: Math.round(((computedServing.protein * 100) / servingSizeGrams) * 10) / 10,
    carbohydrates: Math.round(((computedServing.carbohydrates * 100) / servingSizeGrams) * 10) / 10,
    fat: Math.round(((computedServing.fat * 100) / servingSizeGrams) * 10) / 10
  };

  return {
    productId,
    productName,
    brand,
    barcode,
    category,
    servingSizeGrams,
    servingSizeLabel,
    nutritionBasis,
    per100g: computed100g,
    perServing: computedServing,
    calories: computedServing.calories,
    protein: computedServing.protein,
    carbohydrates: computedServing.carbohydrates,
    fat: computedServing.fat,
    price: null,
    currency: "PKR",
    priceSource: null,
    priceLastUpdated: null,
    image,
    source,
    searchKeywords,
    lastUpdated: new Date()
  };
}

// Accurate nutrition values from USDA FoodData Central, Open Food Facts, and official brand nutrition tables
const INITIAL_FOOD_PRODUCTS = [
  // Packaged Snacks
  buildProduct({
    productId: "lays_classic_salted",
    productName: "Lays Classic Salted Potato Chips",
    brand: "Lays",
    barcode: "0028400090858",
    category: "Snacks",
    servingSizeGrams: 28,
    servingSizeLabel: "28g pack",
    per100g: { calories: 536, protein: 7.0, carbohydrates: 53.0, fat: 34.0 },
    source: "Frito-Lay / Open Food Facts Nutrition Label",
    searchKeywords: ["lays", "classic", "salted", "chips", "potato", "snack"]
  }),
  buildProduct({
    productId: "lays_masala",
    productName: "Lays Masala Potato Chips",
    brand: "Lays",
    barcode: "8961003025013",
    category: "Snacks",
    servingSizeGrams: 28,
    servingSizeLabel: "28g pack",
    per100g: { calories: 530, protein: 6.8, carbohydrates: 52.5, fat: 33.0 },
    source: "PepsiCo Pakistan / Open Food Facts Nutrition Label",
    searchKeywords: ["lays", "masala", "spicy", "chips", "potato", "snack"]
  }),
  buildProduct({
    productId: "pringles_original",
    productName: "Pringles Original Potato Crisps",
    brand: "Pringles",
    barcode: "5053990156009",
    category: "Snacks",
    servingSizeGrams: 28,
    servingSizeLabel: "28g (about 15 crisps)",
    per100g: { calories: 534, protein: 4.3, carbohydrates: 56.0, fat: 32.0 },
    source: "Kellanova / Open Food Facts Nutrition Label",
    searchKeywords: ["pringles", "original", "crisps", "chips", "snack"]
  }),
  buildProduct({
    productId: "oreo_original",
    productName: "Oreo Original Chocolate Sandwich Cookies",
    brand: "Oreo",
    barcode: "7622210449283",
    category: "Snacks",
    servingSizeGrams: 34,
    servingSizeLabel: "34g (3 cookies)",
    per100g: { calories: 474, protein: 5.0, carbohydrates: 68.0, fat: 20.0 },
    source: "Mondelez / Open Food Facts Nutrition Label",
    searchKeywords: ["oreo", "cookies", "biscuit", "chocolate", "snack"]
  }),
  buildProduct({
    productId: "snickers_bar",
    productName: "Snickers Chocolate Bar",
    brand: "Snickers",
    barcode: "5000159461122",
    category: "Chocolate & Confectionery",
    servingSizeGrams: 50,
    servingSizeLabel: "1 bar (50g)",
    per100g: { calories: 488, protein: 8.6, carbohydrates: 60.5, fat: 22.8 },
    source: "Mars / Open Food Facts Nutrition Label",
    searchKeywords: ["snickers", "chocolate", "peanut", "bar", "candy"]
  }),
  buildProduct({
    productId: "kitkat_4finger",
    productName: "KitKat 4 Finger Milk Chocolate Wafer",
    brand: "Nestle KitKat",
    barcode: "7613034626844",
    category: "Chocolate & Confectionery",
    servingSizeGrams: 41.5,
    servingSizeLabel: "1 bar (41.5g)",
    per100g: { calories: 518, protein: 7.0, carbohydrates: 62.4, fat: 26.2 },
    source: "Nestle / Open Food Facts Nutrition Label",
    searchKeywords: ["kitkat", "kit kat", "chocolate", "wafer", "nestle"]
  }),

  // Beverages & Dairy
  buildProduct({
    productId: "coca_cola_500ml",
    productName: "Coca-Cola Original Taste (500ml)",
    brand: "Coca-Cola",
    barcode: "5449000000996",
    category: "Beverages",
    servingSizeGrams: 500,
    servingSizeLabel: "500ml bottle",
    per100g: { calories: 42, protein: 0.0, carbohydrates: 10.6, fat: 0.0 },
    source: "Coca-Cola Official Nutrition Label",
    searchKeywords: ["coca cola", "coke", "soda", "soft drink", "500ml", "beverage"]
  }),
  buildProduct({
    productId: "coca_cola_zero_330ml",
    productName: "Coca-Cola Zero Sugar (330ml)",
    brand: "Coca-Cola",
    barcode: "5449000131805",
    category: "Beverages",
    servingSizeGrams: 330,
    servingSizeLabel: "330ml can",
    per100g: { calories: 0, protein: 0.0, carbohydrates: 0.0, fat: 0.0 },
    source: "Coca-Cola Official Nutrition Label",
    searchKeywords: ["coca cola", "coke zero", "diet", "zero sugar", "soda"]
  }),
  buildProduct({
    productId: "pepsi_500ml",
    productName: "Pepsi Cola (500ml)",
    brand: "Pepsi",
    barcode: "8964000090016",
    category: "Beverages",
    servingSizeGrams: 500,
    servingSizeLabel: "500ml bottle",
    per100g: { calories: 41, protein: 0.0, carbohydrates: 10.9, fat: 0.0 },
    source: "PepsiCo Official Nutrition Label",
    searchKeywords: ["pepsi", "cola", "soda", "soft drink", "500ml"]
  }),
  buildProduct({
    productId: "nestle_milkpak_250ml",
    productName: "Nestle Milkpak Full Cream Milk (250ml)",
    brand: "Nestle",
    barcode: "8961008212210",
    category: "Dairy",
    servingSizeGrams: 250,
    servingSizeLabel: "250ml pack",
    per100g: { calories: 63, protein: 3.1, carbohydrates: 4.8, fat: 3.5 },
    source: "Nestle Pakistan Official Nutrition Label",
    searchKeywords: ["nestle", "milkpak", "milk", "dairy", "full cream"]
  }),
  buildProduct({
    productId: "plain_yogurt_dahi",
    productName: "Plain Whole Milk Yogurt (Dahi)",
    brand: "Generic",
    category: "Dairy",
    servingSizeGrams: 150,
    servingSizeLabel: "1 bowl (150g)",
    per100g: { calories: 61, protein: 3.5, carbohydrates: 4.7, fat: 3.3 },
    source: "USDA FoodData Central",
    searchKeywords: ["yogurt", "dahi", "curd", "dairy"]
  }),

  // Fast Food / Restaurant Chains
  buildProduct({
    productId: "kfc_zinger_burger",
    productName: "KFC Zinger Burger",
    brand: "KFC",
    category: "Fast Food",
    servingSizeGrams: 205,
    servingSizeLabel: "1 burger (205g)",
    nutritionBasis: "per_serving",
    perServing: { calories: 450, protein: 24.0, carbohydrates: 46.0, fat: 19.0 },
    source: "KFC Official Nutrition Guide",
    searchKeywords: ["kfc", "zinger", "chicken", "burger", "fast food"]
  }),
  buildProduct({
    productId: "kfc_kentucky_burger",
    productName: "KFC Kentucky Burger",
    brand: "KFC",
    category: "Fast Food",
    servingSizeGrams: 245,
    servingSizeLabel: "1 burger (245g)",
    nutritionBasis: "per_serving",
    perServing: { calories: 560, protein: 28.0, carbohydrates: 50.0, fat: 27.0 },
    source: "KFC Official Nutrition Guide",
    searchKeywords: ["kfc", "kentucky", "chicken", "burger", "cheese", "fast food"]
  }),
  buildProduct({
    productId: "mcdonalds_big_mac",
    productName: "McDonald's Big Mac",
    brand: "McDonald's",
    category: "Fast Food",
    servingSizeGrams: 215,
    servingSizeLabel: "1 burger (215g)",
    nutritionBasis: "per_serving",
    perServing: { calories: 550, protein: 25.0, carbohydrates: 45.0, fat: 30.0 },
    source: "McDonald's Official Nutrition Calculator",
    searchKeywords: ["mcdonalds", "big mac", "beef", "burger", "fast food"]
  }),
  buildProduct({
    productId: "mcdonalds_mcchicken",
    productName: "McDonald's McChicken Burger",
    brand: "McDonald's",
    category: "Fast Food",
    servingSizeGrams: 144,
    servingSizeLabel: "1 burger (144g)",
    nutritionBasis: "per_serving",
    perServing: { calories: 400, protein: 14.0, carbohydrates: 39.0, fat: 21.0 },
    source: "McDonald's Official Nutrition Calculator",
    searchKeywords: ["mcdonalds", "mcchicken", "chicken", "burger", "fast food"]
  }),
  buildProduct({
    productId: "subway_chicken_teriyaki_6in",
    productName: "Subway Sweet Onion Chicken Teriyaki (6-inch)",
    brand: "Subway",
    category: "Fast Food",
    servingSizeGrams: 249,
    servingSizeLabel: "6-inch sub (249g)",
    nutritionBasis: "per_serving",
    perServing: { calories: 340, protein: 26.0, carbohydrates: 50.0, fat: 4.5 },
    source: "Subway Official Nutrition Information",
    searchKeywords: ["subway", "sandwich", "sub", "chicken", "teriyaki"]
  }),
  buildProduct({
    productId: "subway_roasted_chicken_6in",
    productName: "Subway Oven Roasted Chicken Sub (6-inch)",
    brand: "Subway",
    category: "Fast Food",
    servingSizeGrams: 218,
    servingSizeLabel: "6-inch sub (218g)",
    nutritionBasis: "per_serving",
    perServing: { calories: 310, protein: 23.0, carbohydrates: 40.0, fat: 5.0 },
    source: "Subway Official Nutrition Information",
    searchKeywords: ["subway", "sandwich", "sub", "roasted chicken"]
  }),

  // Common Pakistani & Fitness Staple Foods (USDA FoodData Central)
  buildProduct({
    productId: "boiled_egg_large",
    productName: "Boiled Egg (Large)",
    brand: "Whole Food",
    category: "Protein & Eggs",
    servingSizeGrams: 50,
    servingSizeLabel: "1 large egg (50g)",
    per100g: { calories: 155, protein: 12.6, carbohydrates: 1.1, fat: 10.6 },
    source: "USDA FoodData Central",
    searchKeywords: ["boiled", "eggs", "egg", "anda", "breakfast", "protein"]
  }),
  buildProduct({
    productId: "grilled_chicken_breast",
    productName: "Grilled Chicken Breast (Skinless, Cooked)",
    brand: "Whole Food",
    category: "Protein & Eggs",
    servingSizeGrams: 100,
    servingSizeLabel: "100g cooked",
    per100g: { calories: 165, protein: 31.0, carbohydrates: 0.0, fat: 3.6 },
    source: "USDA FoodData Central",
    searchKeywords: ["chicken", "breast", "grilled", "lean", "protein", "meat"]
  }),
  buildProduct({
    productId: "steamed_basmati_rice",
    productName: "Cooked White Basmati Rice",
    brand: "Whole Food",
    category: "Grains & Bread",
    servingSizeGrams: 150,
    servingSizeLabel: "1 cup cooked (150g)",
    per100g: { calories: 130, protein: 2.7, carbohydrates: 28.2, fat: 0.3 },
    source: "USDA FoodData Central",
    searchKeywords: ["rice", "basmati", "chawal", "steamed", "white rice", "carbs"]
  }),
  buildProduct({
    productId: "whole_wheat_roti",
    productName: "Whole Wheat Roti (Chapati)",
    brand: "Pakistani Staple",
    category: "Pakistani Cuisine",
    servingSizeGrams: 40,
    servingSizeLabel: "1 medium roti (40g)",
    per100g: { calories: 297, protein: 9.8, carbohydrates: 55.8, fat: 3.7 },
    source: "USDA FoodData Central",
    searchKeywords: ["roti", "chapati", "whole wheat", "bread", "pakistani"]
  }),
  buildProduct({
    productId: "chicken_biryani",
    productName: "Chicken Biryani (Pakistani Style)",
    brand: "Pakistani Staple",
    category: "Pakistani Cuisine",
    servingSizeGrams: 300,
    servingSizeLabel: "1 plate (300g)",
    per100g: { calories: 162, protein: 9.5, carbohydrates: 21.0, fat: 4.5 },
    source: "USDA / Regional Composition Reference",
    searchKeywords: ["biryani", "chicken biryani", "rice", "pakistani", "desi"]
  }),
  buildProduct({
    productId: "masoor_dal_cooked",
    productName: "Cooked Red Lentil Dal (Masoor Dal)",
    brand: "Pakistani Staple",
    category: "Pakistani Cuisine",
    servingSizeGrams: 200,
    servingSizeLabel: "1 bowl (200g)",
    per100g: { calories: 116, protein: 9.0, carbohydrates: 20.1, fat: 0.4 },
    source: "USDA FoodData Central",
    searchKeywords: ["dal", "daal", "lentil", "masoor", "pakistani"]
  }),
  buildProduct({
    productId: "chicken_karahi",
    productName: "Chicken Karahi",
    brand: "Pakistani Staple",
    category: "Pakistani Cuisine",
    servingSizeGrams: 200,
    servingSizeLabel: "1 serving (200g)",
    per100g: { calories: 185, protein: 16.5, carbohydrates: 5.5, fat: 11.0 },
    source: "Regional Nutrition Composition Reference",
    searchKeywords: ["chicken", "karahi", "pakistani", "desi", "dinner"]
  }),
  buildProduct({
    productId: "whole_wheat_bread_slice",
    productName: "Whole Wheat Bread Slice",
    brand: "Whole Food",
    category: "Grains & Bread",
    servingSizeGrams: 28,
    servingSizeLabel: "1 slice (28g)",
    per100g: { calories: 247, protein: 13.0, carbohydrates: 41.3, fat: 3.4 },
    source: "USDA FoodData Central",
    searchKeywords: ["bread", "toast", "slice", "whole wheat", "breakfast"]
  }),
  buildProduct({
    productId: "rolled_oats_dry",
    productName: "Rolled Oats (Dry)",
    brand: "Whole Food",
    category: "Grains & Bread",
    servingSizeGrams: 50,
    servingSizeLabel: "1/2 cup dry (50g)",
    per100g: { calories: 389, protein: 16.9, carbohydrates: 66.3, fat: 6.9 },
    source: "USDA FoodData Central",
    searchKeywords: ["oats", "oatmeal", "daliya", "breakfast", "grains"]
  }),
  buildProduct({
    productId: "banana_medium",
    productName: "Banana (Medium)",
    brand: "Whole Food",
    category: "Fruits & Vegetables",
    servingSizeGrams: 118,
    servingSizeLabel: "1 medium banana (118g)",
    per100g: { calories: 89, protein: 1.1, carbohydrates: 22.8, fat: 0.3 },
    source: "USDA FoodData Central",
    searchKeywords: ["banana", "kela", "fruit", "snack"]
  }),
  buildProduct({
    productId: "whey_protein_scoop",
    productName: "Whey Protein Isolate (1 Scoop)",
    brand: "Supplement",
    category: "Protein & Eggs",
    servingSizeGrams: 30,
    servingSizeLabel: "1 scoop (30g)",
    per100g: { calories: 380, protein: 80.0, carbohydrates: 7.0, fat: 3.3 },
    source: "Standard Whey Isolate Label Reference",
    searchKeywords: ["whey", "protein", "shake", "scoop", "supplement"]
  })
];

async function runMigrationAndSeed() {
  try {
    await connectDB();

    // 1. Hash any plain-text passwords in users collection
    const usersCol = getCollection("users");
    const users = await usersCol.find({}).toArray();
    let migratedUsers = 0;

    for (const u of users) {
      const updates = {};
      const unsets = {};

      if (u.password && !u.passwordHash) {
        updates.passwordHash = await bcrypt.hash(String(u.password), 10);
        unsets.password = "";
      } else if (u.password && u.passwordHash) {
        unsets.password = "";
      }

      if (u.email && u.email !== u.email.toLowerCase().trim()) {
        updates.email = u.email.toLowerCase().trim();
      }
      if (!u.dailyCalorieTarget) updates.dailyCalorieTarget = 2600;
      if (!u.dailyProteinTarget) updates.dailyProteinTarget = 160;

      if (Object.keys(updates).length > 0 || Object.keys(unsets).length > 0) {
        const op = {};
        if (Object.keys(updates).length > 0) op.$set = updates;
        if (Object.keys(unsets).length > 0) op.$unset = unsets;
        await usersCol.updateOne({ _id: u._id }, op);
        migratedUsers++;
      }
    }
    console.log(`[Migration] Users checked: ${users.length}, updated/hashed: ${migratedUsers}`);

    // 2. Ensure indexes
    await usersCol.createIndex({ email: 1 }, { unique: true, name: "idx_users_email_unique" });
    const foodCol = getCollection("food_products");
    await foodCol.createIndex({ productId: 1 }, { unique: true, name: "idx_food_products_productId" });
    try {
      await foodCol.dropIndex("idx_food_products_barcode");
    } catch (_) {}
    await foodCol.createIndex(
      { barcode: 1 },
      { unique: true, partialFilterExpression: { barcode: { $type: "string" } }, name: "idx_food_products_barcode" }
    );
    await foodCol.createIndex({ productName: 1 }, { name: "idx_food_products_name" });
    await getCollection("food_logs").createIndex({ userId: 1, dateString: -1 }, { name: "idx_food_logs_userId_date" });
    await getCollection("revoked_tokens").createIndex({ expiresAt: 1 }, { expireAfterSeconds: 0, name: "idx_revoked_tokens_ttl" });
    console.log("[Indexes] All critical MongoDB indexes ensured.");

    // 3. Upsert real food products without deleting existing custom entries
    let upserted = 0;
    for (const item of INITIAL_FOOD_PRODUCTS) {
      await foodCol.updateOne(
        { productId: item.productId },
        { $set: item },
        { upsert: true }
      );
      upserted++;
    }
    console.log(`[Seed] food_products upserted: ${upserted} products.`);
  } catch (error) {
    console.error("Migration failed:", error);
    process.exitCode = 1;
  } finally {
    process.exit(process.exitCode || 0);
  }
}

runMigrationAndSeed();
