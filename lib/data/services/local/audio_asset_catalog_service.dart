import 'package:flutter/services.dart';

class AudioAssetCatalogService {
  static const String audioPrefix = 'assets/audio/';

  List<String>? _cachedAudioAssets;

  Future<List<String>> getAudioAssetPaths() async {
    final cached = _cachedAudioAssets;
    if (cached != null) return cached;

    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets();
    final audioAssets =
        assets.where(_isAudioAsset).toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    _cachedAudioAssets = audioAssets;
    return audioAssets;
  }

  Future<bool> exists(String assetPath) async {
    final paths = await getAudioAssetPaths();
    return paths.contains(assetPath);
  }

  bool isValidAudioAssetPath(String? assetPath) {
    final path = assetPath?.trim().replaceAll('\\', '/');
    if (path == null ||
        path.isEmpty ||
        !path.startsWith(audioPrefix) ||
        path.contains('..') ||
        path.startsWith('/') ||
        RegExp(r'^[A-Za-z]:').hasMatch(path)) {
      return false;
    }
    return _isAudioAsset(path);
  }

  String fileNameOf(String assetPath) {
    return assetPath.split('/').last;
  }

  String mimeTypeOf(String assetPath) {
    final lower = assetPath.toLowerCase();
    if (lower.endsWith('.mp3')) return 'audio/mpeg';
    if (lower.endsWith('.wav')) return 'audio/wav';
    if (lower.endsWith('.m4a')) return 'audio/mp4';
    if (lower.endsWith('.aac')) return 'audio/aac';
    if (lower.endsWith('.ogg')) return 'audio/ogg';
    return 'audio/mpeg';
  }

  bool _isAudioAsset(String path) {
    final lower = path.toLowerCase();
    return path.startsWith(audioPrefix) &&
        (lower.endsWith('.mp3') ||
            lower.endsWith('.wav') ||
            lower.endsWith('.m4a') ||
            lower.endsWith('.aac') ||
            lower.endsWith('.ogg'));
  }
}
