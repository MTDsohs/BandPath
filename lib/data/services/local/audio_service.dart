import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();
  static const unavailableMessage =
      'Audio asset is not available in this build. Please check assets/audio and pubspec.yaml.';
  static const _supportedExtensions = {'.mp3', '.wav', '.m4a', '.aac', '.ogg'};

  Duration _currentPosition = Duration.zero;
  Duration _currentDuration = Duration.zero;
  PlayerState _currentPlayerState = PlayerState.stopped;

  AudioService() {
    _player.onPositionChanged.listen((position) {
      _currentPosition = position;
    });
    _player.onDurationChanged.listen((duration) {
      _currentDuration = duration;
    });
    _player.onPlayerStateChanged.listen((state) {
      _currentPlayerState = state;
      if (state == PlayerState.stopped) {
        _currentPosition = Duration.zero;
      }
    });
  }

  Future<void> playAsset(String assetPath) async {
    final normalized = _toAudioplayersAssetPath(assetPath);
    try {
      await _player.stop();
      _currentPosition = Duration.zero;
      _currentDuration = Duration.zero;
      await _player.play(AssetSource(normalized));
    } catch (_) {
      throw StateError(unavailableMessage);
    }
  }

  Future<void> pause() => _player.pause();

  Future<void> resume() => _player.resume();

  Future<void> stop() => _player.stop();

  Future<void> seekTo(Duration position) async {
    final target = position < Duration.zero ? Duration.zero : position;
    await _player.seek(target);
    _currentPosition = target;
  }

  Future<void> seekBy(Duration offset) async {
    var target = _currentPosition + offset;
    if (target < Duration.zero) {
      target = Duration.zero;
    }
    if (_currentDuration > Duration.zero && target > _currentDuration) {
      target = _currentDuration;
    }
    await seekTo(target);
  }

  Future<void> seekBackward5Seconds() {
    return seekBy(const Duration(seconds: -5));
  }

  Future<void> seekForward5Seconds() {
    return seekBy(const Duration(seconds: 5));
  }

  Stream<Duration> get positionStream => _player.onPositionChanged;

  Stream<Duration> get durationStream => _player.onDurationChanged;

  Stream<PlayerState> get playerStateStream => _player.onPlayerStateChanged;

  Duration get currentPosition => _currentPosition;

  Duration get currentDuration => _currentDuration;

  bool get isPlaying => _currentPlayerState == PlayerState.playing;

  String _toAudioplayersAssetPath(String assetPath) {
    final path = assetPath.trim().replaceAll('\\', '/');
    if (path.isEmpty ||
        !path.startsWith('assets/audio/') ||
        path.contains('..') ||
        path.startsWith('/') ||
        RegExp(r'^[A-Za-z]:').hasMatch(path) ||
        !_supportedExtensions.any(path.toLowerCase().endsWith)) {
      throw StateError(unavailableMessage);
    }
    return path.substring('assets/'.length);
  }
}
