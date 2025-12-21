import 'dart:async';
import 'dart:developer' as developer;
import 'dart:html' as html;
import 'dart:typed_data';
import 'package:record/record.dart';
import '../../domain/managers/recorder_manager.dart';

/// Implementation of RecorderManager for web using record package
class WebRecorderManager implements RecorderManager {
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  int _recordingDuration = 0;
  Timer? _timer;
  String? _currentRecordingPath;
  Uint8List? _currentRecordingBytes;

  final _durationController = StreamController<int>.broadcast();

  @override
  Stream<int> get recordingDurationStream => _durationController.stream;

  @override
  bool get isRecording => _isRecording;

  @override
  Future<void> startRecording() async {
    try {
      developer.log(
        '🎤 WebRecorderManager: Starting recording...',
        name: 'WebRecorderManager',
      );

      // Check if recorder is available
      if (!await _audioRecorder.hasPermission()) {
        developer.log(
          '❌ WebRecorderManager: No microphone permission',
          name: 'WebRecorderManager',
        );
        throw Exception('Microphone permission not granted');
      }

      // Start recording
      // For web, path is required
      // Generate unique filename with timestamp and random component to avoid conflicts
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final random = DateTime.now().microsecondsSinceEpoch % 100000;
      _currentRecordingPath = 'recording_${timestamp}_${random}.m4a';
      final recordingPath = _currentRecordingPath!;
      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: recordingPath,
      );

      _isRecording = true;
      _recordingDuration = 0;
      _durationController.add(0);

      // Start timer to track duration
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _recordingDuration++;
        _durationController.add(_recordingDuration);
      });

      developer.log(
        '✅ WebRecorderManager: Recording started successfully',
        name: 'WebRecorderManager',
      );
    } catch (e) {
      developer.log(
        '❌ WebRecorderManager: Failed to start recording - ${e.toString()}',
        name: 'WebRecorderManager',
        error: e,
      );
      _isRecording = false;
      rethrow;
    }
  }

  @override
  Future<String> stopRecording() async {
    try {
      developer.log(
        '⏹️ WebRecorderManager: Stopping recording...',
        name: 'WebRecorderManager',
      );

      if (!_isRecording) {
        developer.log(
          '⚠️ WebRecorderManager: Not recording, nothing to stop',
          name: 'WebRecorderManager',
        );
        return _currentRecordingPath ?? 'mock-audio-blob-${DateTime.now().millisecondsSinceEpoch}';
      }

      _isRecording = false;
      _timer?.cancel();
      _timer = null;

      // Stop recording and get the file path
      final path = await _audioRecorder.stop();
      
      developer.log(
        '✅ WebRecorderManager: Recording stopped, path: $path',
        name: 'WebRecorderManager',
      );

      // For web, try to read the file as bytes
      // The path might be a blob URL or a file path
      String resultPath = path ?? _currentRecordingPath ?? 'mock-audio-blob-${DateTime.now().millisecondsSinceEpoch}';
      
      // Try to read file as bytes if it's a blob URL or accessible path
      try {
        if (path != null && (path.startsWith('blob:') || path.startsWith('http://') || path.startsWith('https://'))) {
          // Fetch blob as bytes
          final response = await html.HttpRequest.request(
            path,
            method: 'GET',
            responseType: 'arraybuffer',
          );
          _currentRecordingBytes = Uint8List.view(response.response as ByteBuffer);
          developer.log(
            '✅ WebRecorderManager: Read ${_currentRecordingBytes!.length} bytes from blob',
            name: 'WebRecorderManager',
          );
        } else if (path != null) {
          // Try to read as file using FileReader
          try {
            final file = html.File([], path);
            final reader = html.FileReader();
            reader.readAsArrayBuffer(file);
            await reader.onLoadEnd.first;
            _currentRecordingBytes = Uint8List.view(reader.result as ByteBuffer);
            developer.log(
              '✅ WebRecorderManager: Read ${_currentRecordingBytes!.length} bytes from file',
              name: 'WebRecorderManager',
            );
          } catch (e) {
            developer.log(
              '⚠️ WebRecorderManager: Could not read file as bytes, using path: $e',
              name: 'WebRecorderManager',
            );
          }
        }
      } catch (e) {
        developer.log(
          '⚠️ WebRecorderManager: Could not read recording as bytes: $e',
          name: 'WebRecorderManager',
        );
      }
      
      _currentRecordingPath = null; // Clear after stopping
      return resultPath;
    } catch (e) {
      developer.log(
        '❌ WebRecorderManager: Failed to stop recording - ${e.toString()}',
        name: 'WebRecorderManager',
        error: e,
      );
      _isRecording = false;
      _timer?.cancel();
      _timer = null;
      rethrow;
    }
  }

  @override
  Future<void> cancelRecording() async {
    try {
      developer.log(
        '🚫 WebRecorderManager: Cancelling recording...',
        name: 'WebRecorderManager',
      );

      _isRecording = false;
      _timer?.cancel();
      _timer = null;

      // Stop and discard the recording
      try {
        await _audioRecorder.stop();
      } catch (e) {
        // Ignore errors if not recording
      }

      _currentRecordingPath = null;
      _recordingDuration = 0;
      _durationController.add(0);

      developer.log(
        '✅ WebRecorderManager: Recording cancelled',
        name: 'WebRecorderManager',
      );
    } catch (e) {
      developer.log(
        '❌ WebRecorderManager: Failed to cancel recording - ${e.toString()}',
        name: 'WebRecorderManager',
        error: e,
      );
    }
  }

  @override
  void dispose() {
    developer.log(
      '🗑️ WebRecorderManager: Disposing',
      name: 'WebRecorderManager',
    );
    _timer?.cancel();
    _audioRecorder.dispose();
    _durationController.close();
  }
}
