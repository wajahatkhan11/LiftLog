import 'dart:convert';

enum ScanPayloadType { barcode, productId, unsupported }

class ParsedScanPayload {
  final ScanPayloadType type;
  final String? value;
  final String raw;

  const ParsedScanPayload({
    required this.type,
    required this.value,
    required this.raw,
  });

  bool get isValid => type != ScanPayloadType.unsupported && value != null && value!.isNotEmpty;
}

/// Independent, SDK-friendly Barcode & QR payload parser.
/// Safely validates scanned strings and never auto-opens arbitrary URLs.
class ScannerService {
  static final RegExp _numericBarcode = RegExp(r'^\d{8,14}$');
  static final RegExp _liftlogProduct = RegExp(r'^liftlog:product:([a-zA-Z0-9_-]{2,64})$', caseSensitive: false);
  static final RegExp _liftlogBarcode = RegExp(r'^liftlog:barcode:(\d{8,14})$', caseSensitive: false);
  static final RegExp _openFoodFactsUrl = RegExp(r'openfoodfacts\.org/product/(\d{8,14})', caseSensitive: false);

  static ParsedScanPayload parse(String rawInput) {
    final raw = rawInput.trim();
    if (raw.isEmpty) {
      return const ParsedScanPayload(type: ScanPayloadType.unsupported, value: null, raw: '');
    }

    if (_numericBarcode.hasMatch(raw)) {
      return ParsedScanPayload(type: ScanPayloadType.barcode, value: raw, raw: raw);
    }

    final prodMatch = _liftlogProduct.firstMatch(raw);
    if (prodMatch != null) {
      return ParsedScanPayload(type: ScanPayloadType.productId, value: prodMatch.group(1), raw: raw);
    }

    final barMatch = _liftlogBarcode.firstMatch(raw);
    if (barMatch != null) {
      return ParsedScanPayload(type: ScanPayloadType.barcode, value: barMatch.group(1), raw: raw);
    }

    final offMatch = _openFoodFactsUrl.firstMatch(raw);
    if (offMatch != null) {
      return ParsedScanPayload(type: ScanPayloadType.barcode, value: offMatch.group(1), raw: raw);
    }

    if (raw.startsWith('{') && raw.endsWith('}')) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final bc = decoded['barcode']?.toString();
          if (bc != null && _numericBarcode.hasMatch(bc)) {
            return ParsedScanPayload(type: ScanPayloadType.barcode, value: bc, raw: raw);
          }
          final pid = decoded['productId']?.toString();
          if (pid != null && pid.length >= 2 && pid.length <= 64) {
            return ParsedScanPayload(type: ScanPayloadType.productId, value: pid, raw: raw);
          }
        }
      } catch (_) {}
    }

    return ParsedScanPayload(type: ScanPayloadType.unsupported, value: null, raw: raw);
  }
}
