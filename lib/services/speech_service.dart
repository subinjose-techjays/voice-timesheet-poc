import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

enum SpeechServiceStatus { available, notAvailable, permissionDenied }

class SpeechService {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isListening = false;
  String? _audioFilePath;
  Timer? _recordingTimer;
  int _recordingDuration = 0;
  static const int maxRecordingSeconds = 60;

  final StreamController<bool> _listeningController =
      StreamController<bool>.broadcast();
  final StreamController<SpeechServiceStatus> _statusController =
      StreamController<SpeechServiceStatus>.broadcast();
  final StreamController<double> _amplitudeController =
      StreamController<double>.broadcast();
  final StreamController<int> _durationController =
      StreamController<int>.broadcast();

  Stream<bool> get listeningStream => _listeningController.stream;
  Stream<SpeechServiceStatus> get statusStream => _statusController.stream;
  Stream<double> get amplitudeStream => _amplitudeController.stream;
  Stream<int> get durationStream => _durationController.stream;

  bool get isListening => _isListening;
  String? get audioFilePath => _audioFilePath;
  int get recordingDuration => _recordingDuration;

  Future<SpeechServiceStatus> checkAvailability() async {
    if (kIsWeb) {
      return SpeechServiceStatus.notAvailable;
    }

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      return SpeechServiceStatus.permissionDenied;
    }

    return SpeechServiceStatus.available;
  }

  Future<bool> checkAndRequestPermission() async {
    if (kIsWeb) {
      return false;
    }

    // Check current permission status
    var status = await Permission.microphone.status;

    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      // Request permission
      status = await Permission.microphone.request();
      return status.isGranted;
    }

    if (status.isPermanentlyDenied) {
      // User needs to enable from settings
      _statusController.add(SpeechServiceStatus.permissionDenied);
      return false;
    }

    return false;
  }

  Future<bool> startListening() async {
    if (_isListening) return true;

    // Check and request permission
    final hasPermission = await checkAndRequestPermission();
    if (!hasPermission) {
      _statusController.add(SpeechServiceStatus.permissionDenied);
      return false;
    }

    try {
      // Get temp directory for audio file
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      _audioFilePath = '${directory.path}/recording_$timestamp.m4a';

      // Configure and start recording
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: _audioFilePath!,
      );

      _isListening = true;
      _recordingDuration = 0;
      _listeningController.add(true);

      // Start amplitude monitoring
      _startAmplitudeMonitoring();

      // Start duration timer
      _startDurationTimer();

      return true;
    } catch (e) {
      debugPrint('Error starting recording: $e');
      _statusController.add(SpeechServiceStatus.notAvailable);
      return false;
    }
  }

  void _startAmplitudeMonitoring() {
    // Poll amplitude every 100ms for smooth waveform
    Timer.periodic(const Duration(milliseconds: 100), (timer) async {
      if (!_isListening) {
        timer.cancel();
        return;
      }

      try {
        final amplitude = await _recorder.getAmplitude();
        // Normalize amplitude from dB (typically -60 to 0) to 0-1 range
        final normalized = _normalizeAmplitude(amplitude.current);
        _amplitudeController.add(normalized);
      } catch (e) {
        // Ignore amplitude errors
      }
    });
  }

  double _normalizeAmplitude(double dB) {
    // dB typically ranges from -60 (silence) to 0 (max)
    // Normalize to 0-1 range with some boosting for visual effect
    const minDb = -60.0;
    const maxDb = 0.0;

    if (dB < minDb) return 0.0;
    if (dB > maxDb) return 1.0;

    // Linear normalization with slight boost
    final normalized = (dB - minDb) / (maxDb - minDb);
    return (normalized * 1.2).clamp(0.0, 1.0);
  }

  void _startDurationTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isListening) {
        timer.cancel();
        return;
      }

      _recordingDuration++;
      _durationController.add(_recordingDuration);

      // Auto-stop at max duration
      if (_recordingDuration >= maxRecordingSeconds) {
        stopListening();
      }
    });
  }

  Future<String?> stopListening() async {
    if (!_isListening) return _audioFilePath;

    _recordingTimer?.cancel();
    _isListening = false;
    _listeningController.add(false);

    try {
      final path = await _recorder.stop();
      _audioFilePath = path;

      // Verify file exists and has content
      if (path != null) {
        final file = File(path);
        if (await file.exists()) {
          final size = await file.length();
          if (size < 1000) {
            // Less than 1KB, likely empty/invalid
            debugPrint('Recording too short or empty');
            return null;
          }
          return path;
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      return null;
    }
  }

  void cancelRecording() async {
    if (!_isListening) return;

    _recordingTimer?.cancel();
    _isListening = false;
    _listeningController.add(false);

    try {
      await _recorder.stop();
      // Delete the file if it exists
      if (_audioFilePath != null) {
        final file = File(_audioFilePath!);
        if (await file.exists()) {
          await file.delete();
        }
      }
    } catch (e) {
      debugPrint('Error canceling recording: $e');
    }
    _audioFilePath = null;
  }

  String formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> dispose() async {
    _recordingTimer?.cancel();
    await _recorder.dispose();
    await _listeningController.close();
    await _statusController.close();
    await _amplitudeController.close();
    await _durationController.close();
  }
}
