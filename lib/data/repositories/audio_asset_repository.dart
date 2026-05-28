import '../services/local/audio_asset_catalog_service.dart';

class AudioAssetRepository {
  AudioAssetRepository(this._audioAssetCatalogService);

  final AudioAssetCatalogService _audioAssetCatalogService;

  Future<List<String>> getAudioAssetPaths() {
    return _audioAssetCatalogService.getAudioAssetPaths();
  }

  Future<bool> exists(String assetPath) {
    return _audioAssetCatalogService.exists(assetPath);
  }

  bool isValidAudioAssetPath(String? assetPath) {
    return _audioAssetCatalogService.isValidAudioAssetPath(assetPath);
  }

  String fileNameOf(String assetPath) {
    return _audioAssetCatalogService.fileNameOf(assetPath);
  }

  String mimeTypeOf(String assetPath) {
    return _audioAssetCatalogService.mimeTypeOf(assetPath);
  }
}
