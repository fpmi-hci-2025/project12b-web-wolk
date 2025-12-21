import 'dart:async';
import 'dart:developer' as developer;
import 'package:just_audio/just_audio.dart';
import '../../domain/managers/audio_manager.dart';
import '../models/audio_record.dart';

/// Implementation of AudioManager using just_audio for web
class LocalAudioManager implements AudioManager {
  final AudioPlayer _audioPlayer = AudioPlayer();
  AudioRecord? _currentRecord;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration? _duration;

  final _positionController = StreamController<Duration>.broadcast();
  final _durationController = StreamController<Duration?>.broadcast();
  final _playbackStateController = StreamController<bool>.broadcast();

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  LocalAudioManager() {
    _setupListeners();
  }

  void _setupListeners() {
    // Listen to position updates
    _positionSubscription = _audioPlayer.positionStream.listen((position) {
      _position = position;
      _positionController.add(position);
    });

    // Listen to duration updates
    _durationSubscription = _audioPlayer.durationStream.listen((duration) {
      _duration = duration;
      _durationController.add(duration);
    });

    // Listen to player state changes
    _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
      final wasPlaying = _isPlaying;
      _isPlaying = state.playing;
      if (wasPlaying != _isPlaying) {
        _playbackStateController.add(_isPlaying);
      }
    });
  }

  @override
  Stream<Duration> get positionStream => _positionController.stream;

  @override
  Stream<Duration?> get durationStream => _durationController.stream;

  @override
  Stream<bool> get playbackStateStream => _playbackStateController.stream;

  @override
  Duration? get position => _position;

  @override
  Duration? get duration => _duration;

  @override
  bool get isPlaying => _isPlaying;

  @override
  Future<void> load(AudioRecord record) async {
    try {
      developer.log(
        '🎵 LocalAudioManager: Loading audio - ${record.title}, asset: ${record.asset}',
        name: 'LocalAudioManager',
      );

      // Stop current playback before loading new audio
      try {
        await _audioPlayer.stop();
        _isPlaying = false;
        _playbackStateController.add(false);
      } catch (e) {
        // Ignore errors during stop
      }

      _currentRecord = record;

      // Determine if asset is a URL or local path
      final audioSource = record.asset.startsWith('http://') ||
              record.asset.startsWith('https://')
          ? AudioSource.uri(Uri.parse(record.asset))
          : AudioSource.asset(record.asset);

      await _audioPlayer.setAudioSource(audioSource);

      // Reset state after loading new audio
      _isPlaying = false;
      _playbackStateController.add(false);

      // Parse duration string (e.g., "02:10" -> Duration) as fallback
      if (_duration == null) {
        final parts = record.duration.split(':');
        if (parts.length == 2) {
          final minutes = int.parse(parts[0]);
          final seconds = int.parse(parts[1]);
          _duration = Duration(minutes: minutes, seconds: seconds);
          _durationController.add(_duration);
        }
      }

      _position = Duration.zero;
      _positionController.add(_position);

      developer.log(
        '✅ LocalAudioManager: Audio loaded successfully',
        name: 'LocalAudioManager',
      );
    } catch (e) {
      developer.log(
        '❌ LocalAudioManager: Failed to load audio - ${e.toString()}',
        name: 'LocalAudioManager',
        error: e,
      );
      rethrow;
    }
  }

  @override
  Future<void> play() async {
    try {
      if (_currentRecord == null) {
        developer.log(
          '⚠️ LocalAudioManager: No audio record loaded',
          name: 'LocalAudioManager',
        );
        return;
      }

      developer.log(
        '▶️ LocalAudioManager: Playing audio - ${_currentRecord!.title}',
        name: 'LocalAudioManager',
      );

      await _audioPlayer.play();
      _isPlaying = true;
      _playbackStateController.add(true);
    } catch (e) {
      developer.log(
        '❌ LocalAudioManager: Failed to play audio - ${e.toString()}',
        name: 'LocalAudioManager',
        error: e,
      );
      rethrow;
    }
  }

  @override
  Future<void> pause() async {
    try {
      developer.log(
        '⏸️ LocalAudioManager: Pausing audio',
        name: 'LocalAudioManager',
      );
      await _audioPlayer.pause();
      _isPlaying = false;
      _playbackStateController.add(false);
    } catch (e) {
      developer.log(
        '❌ LocalAudioManager: Failed to pause audio - ${e.toString()}',
        name: 'LocalAudioManager',
        error: e,
      );
      rethrow;
    }
  }

  @override
  Future<void> stop() async {
    try {
      developer.log(
        '⏹️ LocalAudioManager: Stopping audio',
        name: 'LocalAudioManager',
      );
      await _audioPlayer.stop();
      _isPlaying = false;
      _position = Duration.zero;
      _positionController.add(_position);
      _playbackStateController.add(false);
    } catch (e) {
      developer.log(
        '❌ LocalAudioManager: Failed to stop audio - ${e.toString()}',
        name: 'LocalAudioManager',
        error: e,
      );
      rethrow;
    }
  }

  @override
  Future<void> seek(Duration position) async {
    try {
      await _audioPlayer.seek(position);
      _position = position;
      _positionController.add(_position);
    } catch (e) {
      developer.log(
        '❌ LocalAudioManager: Failed to seek - ${e.toString()}',
        name: 'LocalAudioManager',
        error: e,
      );
      rethrow;
    }
  }

  @override
  Future<void> seekForward(int seconds) async {
    final newPosition = _position + Duration(seconds: seconds);
    if (_duration != null && newPosition <= _duration!) {
      await seek(newPosition);
    } else if (_duration != null) {
      await seek(_duration!);
    }
  }

  @override
  Future<void> seekBackward(int seconds) async {
    final newPosition = _position - Duration(seconds: seconds);
    if (newPosition >= Duration.zero) {
      await seek(newPosition);
    } else {
      await seek(Duration.zero);
    }
  }

  @override
  void dispose() {
    developer.log(
      '🗑️ LocalAudioManager: Disposing',
      name: 'LocalAudioManager',
    );
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playerStateSubscription?.cancel();
    _positionController.close();
    _durationController.close();
    _playbackStateController.close();
    _audioPlayer.dispose();
  }
}
