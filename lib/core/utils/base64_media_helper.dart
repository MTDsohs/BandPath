import 'dart:convert';
import 'dart:typed_data';

class Base64MediaHelper {
  Base64MediaHelper._();

  static String bytesToBase64(List<int> bytes) => base64Encode(bytes);

  static Uint8List base64ToBytes(String value) {
    return base64Decode(stripDataUrlPrefix(value));
  }

  static String buildDataUrl(String mimeType, String base64Data) {
    final cleanMimeType = mimeType.trim();
    final cleanData = stripDataUrlPrefix(base64Data);
    return 'data:$cleanMimeType;base64,$cleanData';
  }

  static String stripDataUrlPrefix(String value) {
    final trimmed = value.trim();
    final commaIndex = trimmed.indexOf(',');
    if (trimmed.startsWith('data:') && commaIndex != -1) {
      return trimmed.substring(commaIndex + 1);
    }
    return trimmed;
  }

  static int? estimatedBytes(String? base64Data) {
    final cleanData = base64Data == null ? '' : stripDataUrlPrefix(base64Data);
    if (cleanData.isEmpty) return null;
    return (cleanData.length * 3 / 4).ceil();
  }

  static void validateMediaSize({
    required String label,
    required int maxBytes,
    String? base64Data,
    int? sizeBytes,
  }) {
    final bytes = sizeBytes ?? estimatedBytes(base64Data);
    if (bytes != null && bytes > maxBytes) {
      throw StateError('$label exceeds the $maxBytes byte Firestore limit.');
    }
  }

  static void validateMimeType({
    required String label,
    required String? mimeType,
    required Iterable<String> allowedMimeTypes,
  }) {
    final normalized = mimeType?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) {
      throw StateError('$label MIME type is required.');
    }
    if (!allowedMimeTypes
        .map((item) => item.toLowerCase())
        .contains(normalized)) {
      throw StateError('Unsupported $label MIME type: $mimeType.');
    }
  }
}
