import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

/// Store / Product Catalog Screen
/// Browse gym supplements, equipment, and accessories with pictures.
/// Supports category filtering, search, budget-based shopping, and dynamic purchasing saved to MongoDB.
class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final ApiService _api = ApiService();
  bool _isLoading = true;

  List<dynamic> _products = [];
  List<dynamic> _categorySummary = [];
  String _selectedCategory = "All";
  String _searchQuery = "";
  String _sortBy = "name";

  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _budgetCtrl = TextEditingController();

  // Budget plan state
  bool _showBudgetPlan = false;
  Map<String, dynamic>? _budgetPlan;
  bool _isBudgetLoading = false;

  final List<String> _categories = [
    "All",
    "Protein",
    "Pre-Workout",
    "Creatine",
    "Vitamins",
    "Accessories",
    "Apparel",
    "Equipment"
  ];

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadCategorySummary();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    final products = await _api.getStoreProducts(
      category: _selectedCategory == "All" ? null : _selectedCategory,
      query: _searchQuery.isEmpty ? null : _searchQuery,
      sort: _sortBy,
    );
    if (mounted) {
      setState(() {
        _products = products;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadCategorySummary() async {
    final summary = await _api.getStoreCategorySummary();
    if (mounted) {
      setState(() => _categorySummary = summary);
    }
  }

  Future<void> _loadBudgetPlan() async {
    final budget = double.tryParse(_budgetCtrl.text);
    if (budget == null || budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid budget amount in PKR")),
      );
      return;
    }
    setState(() => _isBudgetLoading = true);
    final plan = await _api.getStoreBudgetPlan(budget);
    if (mounted) {
      setState(() {
        _budgetPlan = plan;
        _showBudgetPlan = plan != null;
        _isBudgetLoading = false;
      });
    }
  }

  // Open Checkout / Purchase Dialog
  void _openPurchaseDialog(Map<String, dynamic> product) {
    int quantity = 1;
    final addressCtrl = TextEditingController(text: "Hostel 4, FAST-NUCES Campus");
    String paymentMethod = "Cash on Delivery";
    bool isPurchasing = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final price = product['price'] ?? 0;
            final total = price * quantity;
            final imageUrl = product['imageUrl'] ?? '';

            return AlertDialog(
              backgroundColor: isDark ? AppTheme.surface : AppTheme.lightSurface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  const Icon(Icons.shopping_bag_outlined, color: AppTheme.primaryGreen),
                  const SizedBox(width: 8),
                  const Text("Confirm Purchase", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Summary Header
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: imageUrl.isNotEmpty
                              ? Image.network(
                                  imageUrl,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => _buildFallbackImage(product['category']),
                                )
                              : _buildFallbackImage(product['category']),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product['name'] ?? '',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "${product['category']} • Rs. $price each",
                                style: TextStyle(
                                  color: isDark ? AppTheme.textMuted : AppTheme.lightTextMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),

                    // Quantity Stepper
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Quantity:", style: TextStyle(fontWeight: FontWeight.bold)),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: quantity > 1
                                  ? () => setDialogState(() => quantity--)
                                  : null,
                            ),
                            Text("$quantity", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, color: AppTheme.primaryGreen),
                              onPressed: () => setDialogState(() => quantity++),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Delivery Address
                    TextField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(
                        labelText: "Delivery Address",
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Payment Method Dropdown
                    DropdownButtonFormField<String>(
                      initialValue: paymentMethod,
                      decoration: const InputDecoration(
                        labelText: "Payment Method",
                        prefixIcon: Icon(Icons.payment),
                      ),
                      items: const [
                        DropdownMenuItem(value: "Cash on Delivery", child: Text("Cash on Delivery (COD)")),
                        DropdownMenuItem(value: "EasyPaisa / JazzCash", child: Text("EasyPaisa / JazzCash")),
                        DropdownMenuItem(value: "Debit / Credit Card", child: Text("Debit / Credit Card")),
                      ],
                      onChanged: (val) {
                        if (val != null) setDialogState(() => paymentMethod = val);
                      },
                    ),

                    const SizedBox(height: 16),

                    // Total Amount Banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Total Payable:", style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(
                            "Rs. $total",
                            style: TextStyle(
                              color: AppTheme.primaryGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isPurchasing ? null : () => Navigator.pop(ctx),
                  child: Text("Cancel", style: TextStyle(color: isDark ? AppTheme.textMuted : AppTheme.lightTextMuted)),
                ),
                ElevatedButton(
                  onPressed: isPurchasing
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.of(context);
                          setDialogState(() => isPurchasing = true);
                          final res = await _api.createOrder({
                            "productId": product['_id'] ?? product['name'],
                            "productName": product['name'],
                            "category": product['category'],
                            "price": price,
                            "quantity": quantity,
                            "shippingAddress": addressCtrl.text.trim(),
                            "paymentMethod": paymentMethod,
                          });

                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                          }

                          messenger.showSnackBar(
                            SnackBar(
                              backgroundColor: AppTheme.surfaceSecondary,
                              duration: const Duration(seconds: 4),
                              content: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: AppTheme.primaryGreen),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      res["success"] == true
                                          ? "${res["message"]} Saved to MongoDB orders collection."
                                          : "Order could not be processed.",
                                      style: const TextStyle(color: AppTheme.primaryGreen),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                  child: isPurchasing
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                      : const Text("Confirm & Order", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // View Past Orders Modal
  void _showOrdersHistory() async {
    final orders = await _api.getUserOrders();
    if (!mounted) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppTheme.surface : AppTheme.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "My Orders & Purchases",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "${orders.length} Orders",
                      style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              if (orders.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text("No orders placed yet. Purchase supplements above!"),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: orders.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final ord = orders[idx];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.surfaceSecondary : AppTheme.lightSurfaceSecondary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.local_shipping_outlined, color: AppTheme.primaryGreen),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ord['productName'] ?? 'Order',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Order #${ord['orderId'] ?? ''} • ${ord['orderStatus'] ?? 'Confirmed'}",
                                    style: const TextStyle(color: AppTheme.primaryGreen, fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    "Method: ${ord['paymentMethod'] ?? 'COD'}",
                                    style: TextStyle(color: isDark ? AppTheme.textMuted : AppTheme.lightTextMuted, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              "Rs. ${ord['totalAmount'] ?? ord['price']}",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFallbackImage(String? category) {
    return Container(
      width: 60,
      height: 60,
      color: AppTheme.primaryGreen.withValues(alpha: 0.12),
      child: Icon(_getCategoryIcon(category ?? ''), color: AppTheme.primaryGreen, size: 28),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("GymStore & Catalog"),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: "My Orders",
            onPressed: _showOrdersHistory,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh Catalog",
            onPressed: () {
              _loadProducts();
              _loadCategorySummary();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Budget Planner Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.surface : AppTheme.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.account_balance_wallet, color: AppTheme.primaryGreen, size: 20),
                      SizedBox(width: 8),
                      Text(
                        "Budget Shopping Planner",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Enter your budget and get an automated supplement stack recommendation",
                    style: TextStyle(color: isDark ? AppTheme.textMuted : AppTheme.lightTextMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _budgetCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: "Budget (PKR)",
                            hintText: "e.g. 5000",
                            prefixText: "Rs. ",
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _isBudgetLoading ? null : _loadBudgetPlan,
                        child: _isBudgetLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                              )
                            : const Text("Plan Stack", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),

                  // Budget Plan Results
                  if (_showBudgetPlan && _budgetPlan != null) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildBudgetStat("Budget", "Rs. ${_budgetPlan!['budget']}", AppTheme.primaryGreen),
                        _buildBudgetStat("Total Cost", "Rs. ${_budgetPlan!['totalCost']}", AppTheme.accentBlue),
                        _buildBudgetStat("Remaining", "Rs. ${_budgetPlan!['remaining']}", AppTheme.warningOrange),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "${_budgetPlan!['itemCount']} recommended items within budget:",
                      style: TextStyle(
                        color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...(_budgetPlan!['data'] as List<dynamic>? ?? []).map((item) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.surfaceSecondary : AppTheme.lightSurfaceSecondary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: item['imageUrl'] != null && (item['imageUrl'] as String).isNotEmpty
                                  ? Image.network(
                                      item['imageUrl'],
                                      width: 44,
                                      height: 44,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => _buildFallbackImage(item['category']),
                                    )
                                  : _buildFallbackImage(item['category']),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['name'] ?? '',
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    "${item['category']} • ${item['brand'] ?? ''}",
                                    style: TextStyle(color: isDark ? AppTheme.textMuted : AppTheme.lightTextMuted, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              "Rs. ${item['price']}",
                              style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              icon: const Icon(Icons.add_shopping_cart, size: 18, color: AppTheme.primaryGreen),
                              onPressed: () => _openPurchaseDialog(item),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Category Summary Cards with MongoDB Aggregations
            if (_categorySummary.isNotEmpty) ...[
              const Text(
                "Category Breakdown",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 90,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categorySummary.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                  itemBuilder: (context, idx) {
                    final cat = _categorySummary[idx];
                    final isSelected = _selectedCategory == (cat['category'] ?? '');

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = isSelected ? "All" : (cat['category'] ?? 'All');
                        });
                        _loadProducts();
                      },
                      child: Container(
                        width: 140,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryGreen.withValues(alpha: 0.15)
                              : (isDark ? AppTheme.surface : AppTheme.lightSurface),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryGreen
                                : (isDark ? AppTheme.dividerColor : AppTheme.lightDivider),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              cat['category'] ?? '',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            Text(
                              "${cat['totalProducts']} items • Avg Rs. ${(cat['avgPrice'] ?? 0).toStringAsFixed(0)}",
                              style: TextStyle(
                                color: isDark ? AppTheme.textMuted : AppTheme.lightTextMuted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Search Bar & Sort Dropdown
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: "Search supplements & gear...",
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _searchQuery = "");
                                _loadProducts();
                              },
                            )
                          : null,
                    ),
                    onSubmitted: (val) {
                      setState(() => _searchQuery = val.trim());
                      _loadProducts();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                PopupMenuButton<String>(
                  icon: Icon(Icons.sort),
                  color: isDark ? AppTheme.surface : AppTheme.lightSurface,
                  onSelected: (val) {
                    setState(() => _sortBy = val);
                    _loadProducts();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: "name", child: Text("Name (A-Z)")),
                    PopupMenuItem(value: "price_asc", child: Text("Price: Low → High")),
                    PopupMenuItem(value: "price_desc", child: Text("Price: High → Low")),
                    PopupMenuItem(value: "rating", child: Text("Top Customer Rated")),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Category Chips
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final cat = _categories[idx];
                  final selected = _selectedCategory == cat;
                  return FilterChip(
                    label: Text(
                      cat,
                      style: TextStyle(
                        color: selected ? Colors.black : (isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                    selected: selected,
                    selectedColor: AppTheme.primaryGreen,
                    backgroundColor: isDark ? AppTheme.surfaceSecondary : AppTheme.lightSurfaceSecondary,
                    checkmarkColor: Colors.black,
                    side: BorderSide(
                      color: selected ? AppTheme.primaryGreen : (isDark ? AppTheme.dividerColor : AppTheme.lightDivider),
                    ),
                    onSelected: (_) {
                      setState(() => _selectedCategory = cat);
                      _loadProducts();
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Products Found Label
            Text(
              "${_products.length} product${_products.length != 1 ? 's' : ''} available in store",
              style: TextStyle(color: isDark ? AppTheme.textMuted : AppTheme.lightTextMuted, fontSize: 12),
            ),
            const SizedBox(height: 10),

            // Product List
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(color: AppTheme.primaryGreen),
                ),
              )
            else if (_products.isEmpty)
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.surface : AppTheme.lightSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isDark ? AppTheme.dividerColor : AppTheme.lightDivider),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.storefront, size: 48, color: isDark ? AppTheme.textMuted : AppTheme.lightTextMuted),
                      const SizedBox(height: 10),
                      Text(
                        "No products found",
                        style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary, fontSize: 15),
                      ),
                      Text(
                        "Try a different category filter or search term",
                        style: TextStyle(color: isDark ? AppTheme.textMuted : AppTheme.lightTextMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _products.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, idx) {
                  final p = _products[idx];
                  return _buildProductCard(p);
                },
              ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = product['name'] ?? 'Product';
    final category = product['category'] ?? '';
    final price = product['price'] ?? 0;
    final brand = product['brand'] ?? '';
    final description = product['description'] ?? '';
    final rating = (product['rating'] ?? 0).toDouble();
    final tags = (product['tags'] as List<dynamic>?) ?? [];
    final weight = product['weight'] ?? '';
    final servings = product['servings'];
    final imageUrl = (product['imageUrl'] as String?) ?? '';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surface : AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppTheme.dividerColor : AppTheme.lightDivider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image / Thumbnail with Fallback
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: isDark ? AppTheme.surfaceSecondary : AppTheme.lightSurfaceSecondary,
                              child: const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGreen),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) => _buildFallbackImage(category),
                        )
                      : _buildFallbackImage(category),
                ),
              ),
              const SizedBox(width: 14),

              // Title, brand, and category
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "$brand${weight.isNotEmpty ? ' • $weight' : ''}${servings != null ? ' • $servings servings' : ''}",
                      style: TextStyle(color: isDark ? AppTheme.textMuted : AppTheme.lightTextMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.accentBlue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(color: AppTheme.accentBlue, fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.star, color: AppTheme.warningOrange, size: 14),
                        const SizedBox(width: 2),
                        Text(
                          rating.toStringAsFixed(1),
                          style: const TextStyle(color: AppTheme.warningOrange, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Price & Buy Button
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "Rs. $price",
                      style: const TextStyle(
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () => _openPurchaseDialog(product),
                    icon: const Icon(Icons.shopping_cart, size: 15, color: Colors.black),
                    label: const Text("Buy", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: const Size(60, 32),
                    ),
                  ),
                ],
              ),
            ],
          ),

          if (description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              description,
              style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary, fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          if (tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: tags.map<Widget>((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.surfaceSecondary : AppTheme.lightSurfaceSecondary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tag.toString(),
                    style: TextStyle(color: isDark ? AppTheme.textMuted : AppTheme.lightTextMuted, fontSize: 10),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBudgetStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Protein':
        return Icons.local_drink;
      case 'Pre-Workout':
        return Icons.flash_on;
      case 'Creatine':
        return Icons.science;
      case 'Vitamins':
        return Icons.medication;
      case 'Accessories':
        return Icons.sports;
      case 'Apparel':
        return Icons.checkroom;
      case 'Equipment':
        return Icons.fitness_center;
      default:
        return Icons.shopping_bag;
    }
  }
}
