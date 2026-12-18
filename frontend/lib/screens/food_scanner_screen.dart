import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/api_service.dart';
import '../services/nutrition_calculator.dart';
import '../services/scanner_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';
import 'food_search_screen.dart';

class FoodScannerScreen extends StatefulWidget {
  final String initialMealType;
  final String? selectedDate;

  const FoodScannerScreen({
    super.key,
    this.initialMealType = "Snack",
    this.selectedDate,
  });

  @override
  State<FoodScannerScreen> createState() => _FoodScannerScreenState();
}

class _FoodScannerScreenState extends State<FoodScannerScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _manualCodeController = TextEditingController();

  MobileScannerController? _scannerController;
  bool _cameraMode = true;
  bool _isLookingUp = false;
  bool _torchOn = false;
  bool _hasScanned = false;
  bool _didLogFood = false;

  Map<String, dynamic>? _matchedProduct;
  String? _notFoundMessage;
  String? _lastScannedRaw;

  String _mealType = "Snack";
  String _entryMode = "servings";
  final TextEditingController _qtyController = TextEditingController(text: "1");

  @override
  void initState() {
    super.initState();
    _mealType = widget.initialMealType;
    _initScanner();
  }

  void _initScanner() {
    _scannerController = MobileScannerController(
      facing: CameraFacing.back,
      detectionSpeed: DetectionSpeed.noDuplicates,
      formats: const [
        BarcodeFormat.ean13,
        BarcodeFormat.ean8,
        BarcodeFormat.upcA,
        BarcodeFormat.upcE,
        BarcodeFormat.qrCode,
      ],
    );
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    _manualCodeController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  Future<void> _handleDetectedCode(String rawCode) async {
    if (_isLookingUp || rawCode.trim().isEmpty) return;

    // Stop camera immediately after successful detection
    await _scannerController?.stop();

    final parsed = ScannerService.parse(rawCode);
    setState(() {
      _hasScanned = true;
      _isLookingUp = true;
      _matchedProduct = null;
      _notFoundMessage = null;
      _lastScannedRaw = rawCode.trim();
    });

    if (!parsed.isValid) {
      setState(() {
        _isLookingUp = false;
        _notFoundMessage = "Product not found. Would you like to search manually?";
      });
      return;
    }

    final result = await _api.lookupBarcode(rawCode.trim());
    if (!mounted) return;

    if (result["found"] == true && result["product"] != null) {
      setState(() {
        _isLookingUp = false;
        _matchedProduct = result["product"] as Map<String, dynamic>;
        _entryMode = "servings";
        _qtyController.text = "1";
      });
    } else {
      setState(() {
        _isLookingUp = false;
        _notFoundMessage =
            result["message"]?.toString() ?? "Product not found. Would you like to search manually?";
      });
    }
  }

  Future<void> _resetScanner() async {
    setState(() {
      _hasScanned = false;
      _matchedProduct = null;
      _notFoundMessage = null;
      _lastScannedRaw = null;
    });
    if (_cameraMode) {
      await _scannerController?.start();
    }
  }

  Future<void> _logMatchedProduct() async {
    final p = _matchedProduct;
    if (p == null) return;
    final qty = double.tryParse(_qtyController.text) ?? 0;
    if (qty <= 0) return;

    setState(() => _isLookingUp = true);
    final res = await _api.addFoodEntry({
      "productId": p["productId"],
      "barcode": p["barcode"],
      "mealType": _mealType,
      "entryMode": _entryMode,
      "quantity": qty,
      "date": widget.selectedDate,
      "source": "barcode",
    });

    if (!mounted) return;
    setState(() => _isLookingUp = false);

    if (res["success"] == true) {
      _didLogFood = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${p["productName"]} added to $_mealType!")),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res["message"]?.toString() ?? "Failed to log food.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_didLogFood);
      },
      child: Scaffold(
        backgroundColor: AppTheme.bg(context),
        appBar: AppBar(
          title: const Text("Scan Product"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(_didLogFood),
          ),
          actions: [
            if (_cameraMode && !_hasScanned)
              IconButton(
                tooltip: "Toggle Flashlight",
                icon: Icon(_torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded),
                onPressed: () {
                  _scannerController?.toggleTorch();
                  setState(() => _torchOn = !_torchOn);
                },
              ),
            TextButton.icon(
              onPressed: () async {
                await _scannerController?.stop();
                if (!context.mounted) return;
                final logged = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FoodSearchScreen(
                      initialMealType: _mealType,
                      selectedDate: widget.selectedDate,
                    ),
                  ),
                );
                if (logged == true && context.mounted) {
                  Navigator.of(context).pop(true);
                }
              },
              icon: Icon(Icons.search, size: 18, color: AppTheme.ink(context)),
              label: Text("Search", style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Mode Switch: Camera Scan vs Manual Barcode/QR Input
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: true,
                      icon: Icon(Icons.camera_alt_outlined, size: 18),
                      label: Text("Camera", overflow: TextOverflow.ellipsis),
                    ),
                    ButtonSegment(
                      value: false,
                      icon: Icon(Icons.keyboard_outlined, size: 18),
                      label: Text("Manual / Demo", overflow: TextOverflow.ellipsis),
                    ),
                  ],
                  selected: {_cameraMode},
                  onSelectionChanged: (selection) async {
                    final nextCamera = selection.first;
                    setState(() => _cameraMode = nextCamera);
                    if (nextCamera && !_hasScanned) {
                      await _scannerController?.start();
                    } else {
                      await _scannerController?.stop();
                    }
                  },
                ),
                const SizedBox(height: 16),

                if (_cameraMode && !_hasScanned) _buildCameraPreview(),
                if (!_cameraMode && !_hasScanned) _buildManualBarcodePanel(),

                if (_isLookingUp) ...[
                  const SizedBox(height: 36),
                  const LoadingIndicator(message: "Looking up product nutrition..."),
                ],

                if (!_isLookingUp && _matchedProduct != null) _buildMatchedProductCard(),
                if (!_isLookingUp && _notFoundMessage != null) _buildNotFoundCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Container(
              color: AppTheme.charcoal,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MobileScanner(
                    controller: _scannerController,
                    onDetect: (capture) {
                      if (_hasScanned) return;
                      for (final barcode in capture.barcodes) {
                        final raw = barcode.rawValue;
                        if (raw != null && raw.trim().isNotEmpty) {
                          _handleDetectedCode(raw);
                          break;
                        }
                      }
                    },
                    errorBuilder: (context, error, child) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.videocam_off_rounded, color: AppTheme.primaryLime, size: 42),
                              const SizedBox(height: 12),
                              const Text(
                                "Camera Unavailable",
                                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Camera permission was denied or no back camera is available on this device. You can enter a barcode manually or search by name.",
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                              const SizedBox(height: 14),
                              PrimaryButton(
                                label: "Enter Barcode Manually",
                                fullWidth: false,
                                onPressed: () => setState(() => _cameraMode = false),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const ScannerOverlay(
                    instruction: "Place the product barcode or QR code inside the frame",
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "Supports EAN-13, EAN-8, UPC-A, UPC-E, and recognized product QR codes. Prefers back camera on mobile devices.",
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildManualBarcodePanel() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: AppTheme.shadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Enter Barcode or Product QR Code",
            style: TextStyle(color: AppTheme.ink(context), fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            "Type a packaged product barcode (e.g. EAN-13) or LiftLog QR payload to test lookup against MongoDB and Open Food Facts.",
            style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 13),
          ),
          const SizedBox(height: 14),
          InputField(
            controller: _manualCodeController,
            label: "Barcode / QR payload",
            hint: "e.g. 0028400090858",
            prefixIcon: Icons.qr_code_2_rounded,
            onSubmitted: _handleDetectedCode,
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: "Look Up Product",
            icon: Icons.search_rounded,
            onPressed: () => _handleDetectedCode(_manualCodeController.text),
          ),
          const SizedBox(height: 18),
          Text(
            "Quick Test Barcodes (Catalog):",
            style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _quickCodeChip("Lays Classic (0028400090858)", "0028400090858"),
              _quickCodeChip("Coca-Cola 500ml", "5449000000996"),
              _quickCodeChip("Oreo Original", "7622210449283"),
              _quickCodeChip("QR: KFC Kentucky", "liftlog:product:kfc_kentucky_burger"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickCodeChip(String label, String code) {
    return ActionChip(
      label: Text(label, style: TextStyle(color: AppTheme.ink(context), fontSize: 12, fontWeight: FontWeight.w600)),
      backgroundColor: AppTheme.cardAlt(context),
      side: BorderSide(color: AppTheme.border(context)),
      onPressed: () {
        _manualCodeController.text = code;
        _handleDetectedCode(code);
      },
    );
  }

  Widget _buildMatchedProductCard() {
    final p = _matchedProduct!;
    final servingGrams = (p["servingSizeGrams"] as num?)?.toDouble() ?? 100.0;
    final per100g = (p["per100g"] as Map<String, dynamic>?) ?? {};
    final perServing = (p["perServing"] as Map<String, dynamic>?) ?? {};
    final qty = double.tryParse(_qtyController.text) ?? 0;

    final macros = _entryMode == "grams"
        ? NutritionCalculator.fromPer100g(per100g: per100g, grams: qty)
        : NutritionCalculator.fromServings(perServing: perServing, servings: qty);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.primaryLime, width: 1.5),
        boxShadow: AppTheme.shadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.limeTint(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.check_circle_rounded, color: AppTheme.accent(context)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Product Identified",
                      style: TextStyle(color: AppTheme.accent(context), fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      p["productName"] ?? "Product",
                      style: TextStyle(color: AppTheme.ink(context), fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            "${p["brand"] ?? "Brand"}  •  Serving: ${p["servingSizeLabel"] ?? "${servingGrams.toInt()}g"}  •  ${p["price"] != null ? "${p["currency"] ?? "PKR"} ${p["price"]}" : "Price unavailable"}",
            style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 13),
          ),
          if (p["source"] != null)
            Text(
              "Source: ${p["source"]}  •  Code: $_lastScannedRaw",
              style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 11.5),
            ),
          const SizedBox(height: 16),

          Wrap(
            spacing: 8,
            children: ["Breakfast", "Lunch", "Dinner", "Snack"].map((m) {
              final selected = _mealType == m;
              return ChoiceChip(
                label: Text(m),
                selected: selected,
                selectedColor: AppTheme.primaryLime,
                onSelected: (_) => setState(() => _mealType = m),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: "servings", label: Text("Servings")),
              ButtonSegment(value: "grams", label: Text("Grams (g)")),
            ],
            selected: {_entryMode},
            onSelectionChanged: (val) {
              setState(() {
                _entryMode = val.first;
                _qtyController.text =
                    _entryMode == "grams" ? servingGrams.toStringAsFixed(0) : "1";
              });
            },
          ),
          const SizedBox(height: 12),
          InputField(
            controller: _qtyController,
            label: _entryMode == "grams" ? "Quantity (grams)" : "Number of servings",
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.cardAlt(context),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _macroCol("Calories", "${macros.calories} kcal"),
                _macroCol("Protein", "${macros.protein}g"),
                _macroCol("Carbs", "${macros.carbohydrates}g"),
                _macroCol("Fat", "${macros.fat}g"),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: "Add to Daily Food Log",
            icon: Icons.add_rounded,
            onPressed: _logMatchedProduct,
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: "Scan Another Product",
            icon: Icons.qr_code_scanner_rounded,
            onPressed: _resetScanner,
          ),
        ],
      ),
    );
  }

  Widget _buildNotFoundCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.border(context)),
      ),
      child: Column(
        children: [
          const Icon(Icons.help_outline_rounded, size: 42, color: AppTheme.warningOrange),
          const SizedBox(height: 12),
          Text(
            _notFoundMessage ?? "Product not found. Would you like to search manually?",
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.ink(context), fontSize: 16, fontWeight: FontWeight.w800),
          ),
          if (_lastScannedRaw != null) ...[
            const SizedBox(height: 4),
            Text(
              "Scanned code: $_lastScannedRaw",
              style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 12.5),
            ),
          ],
          const SizedBox(height: 18),
          PrimaryButton(
            label: "Search Manually",
            icon: Icons.search_rounded,
            onPressed: () async {
              final logged = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => FoodSearchScreen(
                    initialMealType: _mealType,
                    selectedDate: widget.selectedDate,
                  ),
                ),
              );
              if (logged == true && mounted) {
                Navigator.of(context).pop(true);
              }
            },
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: "Try Scanning Again",
            icon: Icons.refresh_rounded,
            onPressed: _resetScanner,
          ),
        ],
      ),
    );
  }

  Widget _macroCol(String label, String value) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 11.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        Text(value, style: TextStyle(color: AppTheme.ink(context), fontSize: 15, fontWeight: FontWeight.w800)),
      ],
    );
  }
}
