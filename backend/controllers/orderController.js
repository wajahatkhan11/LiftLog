const { getCollection } = require("../config/db");
const { ObjectId } = require("mongodb");

// POST /api/v1/orders - Create a new order / purchase for authenticated user
exports.createOrder = async (req, res) => {
  try {
    const userId = req.user.userId;
    const {
      productId,
      productName,
      price,
      quantity = 1,
      category,
      shippingAddress,
      paymentMethod = "Cash on Delivery"
    } = req.body;

    if (!productId) {
      return res.status(400).json({ success: false, message: "productId is required" });
    }

    const totalAmount = Number(price) * Number(quantity);

    const order = {
      orderId: "ORD_" + Date.now().toString().slice(-6),
      userId,
      productId: typeof productId === "string" && productId.length === 24 ? new ObjectId(productId) : productId,
      productName: productName || "Fitness Product",
      category: category || "Supplement",
      price: Number(price),
      quantity: Number(quantity),
      totalAmount,
      shippingAddress: shippingAddress || "Default Athlete Address",
      paymentMethod,
      orderStatus: "Confirmed",
      orderDate: new Date(),
      createdAt: new Date()
    };

    const result = await getCollection("orders").insertOne(order);
    order._id = result.insertedId;

    res.status(201).json({
      success: true,
      message: `Purchase confirmed! Order #${order.orderId} created successfully.`,
      data: order
    });
  } catch (error) {
    console.error("createOrder error:", error);
    res.status(500).json({ success: false, message: "Failed to create order." });
  }
};

// GET /api/v1/orders - Get authenticated user's orders
exports.getUserOrders = async (req, res) => {
  try {
    const userId = req.user.userId;
    const orders = await getCollection("orders")
      .find({ userId })
      .sort({ orderDate: -1 })
      .toArray();

    res.json({ success: true, count: orders.length, data: orders });
  } catch (error) {
    console.error("getUserOrders error:", error);
    res.status(500).json({ success: false, message: "Failed to load orders." });
  }
};
