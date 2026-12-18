const { getCollection } = require("../config/db");
const { ObjectId } = require("mongodb");

/**
 * LiftLog - Store / Product Catalog Controller
 * Manages gym supplement and equipment products stored in MongoDB.
 * Demonstrates: CRUD, aggregation ($group, $match), array operators.
 */

// GET /api/store - List all products (optional filters: category, minPrice, maxPrice, search, budget)
exports.getProducts = async (req, res) => {
  try {
    const { category, minPrice, maxPrice, q, budget, sort } = req.query;

    const filter = { inStock: true };

    if (category && category !== "All") {
      filter.category = category;
    }

    if (q) {
      filter.name = { $regex: q, $options: "i" };
    }

    if (minPrice || maxPrice) {
      filter.price = {};
      if (minPrice) filter.price.$gte = Number(minPrice);
      if (maxPrice) filter.price.$lte = Number(maxPrice);
    }

    // Budget filter: only show products within the budget
    if (budget) {
      filter.price = filter.price || {};
      filter.price.$lte = Number(budget);
    }

    let sortOption = { name: 1 };
    if (sort === "price_asc") sortOption = { price: 1 };
    if (sort === "price_desc") sortOption = { price: -1 };
    if (sort === "rating") sortOption = { rating: -1 };
    if (sort === "newest") sortOption = { createdAt: -1 };

    const products = await getCollection("store")
      .find(filter)
      .sort(sortOption)
      .toArray();

    res.json({ success: true, count: products.length, data: products });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};

// GET /api/store/:id - Get single product by ID
exports.getProductById = async (req, res) => {
  try {
    const product = await getCollection("store").findOne({
      _id: new ObjectId(req.params.id),
    });
    if (!product) {
      return res.status(404).json({ success: false, message: "Product not found" });
    }
    res.json({ success: true, data: product });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};

// GET /api/store/categories/summary - Aggregation: products per category with avg price
exports.getCategorySummary = async (req, res) => {
  try {
    const summary = await getCollection("store")
      .aggregate([
        { $match: { inStock: true } },
        {
          $group: {
            _id: "$category",
            totalProducts: { $sum: 1 },
            avgPrice: { $avg: "$price" },
            minPrice: { $min: "$price" },
            maxPrice: { $max: "$price" },
          },
        },
        { $sort: { totalProducts: -1 } },
        {
          $project: {
            category: "$_id",
            totalProducts: 1,
            avgPrice: { $round: ["$avgPrice", 2] },
            minPrice: 1,
            maxPrice: 1,
            _id: 0,
          },
        },
      ])
      .toArray();

    res.json({ success: true, data: summary });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};

// POST /api/store - Add a new product
exports.createProduct = async (req, res) => {
  try {
    const { name, category, price, description, brand, servings, weight, rating, tags, imageUrl } = req.body;

    if (!name || !category || !price) {
      return res.status(400).json({ success: false, message: "Name, category, and price are required" });
    }

    const product = {
      name,
      category,
      price: Number(price),
      description: description || "",
      brand: brand || "",
      servings: servings ? Number(servings) : null,
      weight: weight || "",
      rating: rating ? Number(rating) : 0,
      tags: tags || [],
      imageUrl: imageUrl || "",
      inStock: true,
      createdAt: new Date(),
    };

    const result = await getCollection("store").insertOne(product);
    product._id = result.insertedId;

    res.status(201).json({ success: true, message: "Product added to store", data: product });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};

// PUT /api/store/:id - Update a product
exports.updateProduct = async (req, res) => {
  try {
    const updateData = { ...req.body };
    if (updateData.price) updateData.price = Number(updateData.price);
    if (updateData.rating) updateData.rating = Number(updateData.rating);
    updateData.updatedAt = new Date();

    const result = await getCollection("store").updateOne(
      { _id: new ObjectId(req.params.id) },
      { $set: updateData }
    );

    if (result.matchedCount === 0) {
      return res.status(404).json({ success: false, message: "Product not found" });
    }

    res.json({ success: true, message: "Product updated" });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};

// DELETE /api/store/:id - Remove a product
exports.deleteProduct = async (req, res) => {
  try {
    const result = await getCollection("store").deleteOne({
      _id: new ObjectId(req.params.id),
    });

    if (result.deletedCount === 0) {
      return res.status(404).json({ success: false, message: "Product not found" });
    }

    res.json({ success: true, message: "Product deleted" });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};

// GET /api/store/budget-plan/:budget - Get a recommended set of products within a budget
exports.getBudgetPlan = async (req, res) => {
  try {
    const budget = Number(req.params.budget);
    if (!budget || budget <= 0) {
      return res.status(400).json({ success: false, message: "Provide a valid budget amount" });
    }

    // Get the highest-rated product from each essential category within budget
    const essentialCategories = ["Protein", "Pre-Workout", "Vitamins", "Creatine"];
    const plan = [];
    let remaining = budget;

    for (const cat of essentialCategories) {
      if (remaining <= 0) break;

      const best = await getCollection("store")
        .find({ category: cat, inStock: true, price: { $lte: remaining } })
        .sort({ rating: -1, price: 1 })
        .limit(1)
        .toArray();

      if (best.length > 0) {
        plan.push(best[0]);
        remaining -= best[0].price;
      }
    }

    // Fill remaining budget with other affordable items
    if (remaining > 0) {
      const existingIds = plan.map((p) => p._id);
      const extras = await getCollection("store")
        .find({
          inStock: true,
          price: { $lte: remaining },
          _id: { $nin: existingIds },
        })
        .sort({ rating: -1 })
        .limit(3)
        .toArray();

      for (const item of extras) {
        if (remaining >= item.price) {
          plan.push(item);
          remaining -= item.price;
        }
      }
    }

    const totalCost = plan.reduce((sum, p) => sum + p.price, 0);

    res.json({
      success: true,
      budget,
      totalCost: Math.round(totalCost * 100) / 100,
      remaining: Math.round(remaining * 100) / 100,
      itemCount: plan.length,
      data: plan,
    });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};
