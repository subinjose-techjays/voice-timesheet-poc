import 'dart:async';
import 'package:flutter/foundation.dart';

enum SpeechServiceStatus { available, notAvailable, permissionDenied }

class SpeechService {
  bool _isListening = false;
  String _transcription = '';
  Timer? _silenceTimer;

  final StreamController<String> _transcriptionController =
      StreamController<String>.broadcast();
  final StreamController<bool> _listeningController =
      StreamController<bool>.broadcast();
  final StreamController<SpeechServiceStatus> _statusController =
      StreamController<SpeechServiceStatus>.broadcast();

  Stream<String> get transcriptionStream => _transcriptionController.stream;
  Stream<bool> get listeningStream => _listeningController.stream;
  Stream<SpeechServiceStatus> get statusStream => _statusController.stream;

  bool get isListening => _isListening;
  String get transcription => _transcription;

  Future<SpeechServiceStatus> checkAvailability() async {
    if (kIsWeb) {
      // Web Speech API availability check would be done via JS interop
      // For POC, assume available on web
      return SpeechServiceStatus.available;
    }
    return SpeechServiceStatus.notAvailable;
  }

  Future<bool> startListening() async {
    if (_isListening) return true;

    final status = await checkAvailability();
    if (status != SpeechServiceStatus.available) {
      _statusController.add(status);
      return false;
    }

    _isListening = true;
    _transcription = '';
    _listeningController.add(true);

    // In a real implementation, this would use Web Speech API via JS interop
    // For POC, we'll simulate with a placeholder that allows manual input
    _startSilenceTimer();

    return true;
  }

  void stopListening() {
    if (!_isListening) return;

    _silenceTimer?.cancel();
    _isListening = false;
    _listeningController.add(false);
  }

  void updateTranscription(String text) {
    _transcription = text;
    _transcriptionController.add(text);
    _resetSilenceTimer();
  }

  void _startSilenceTimer() {
    _silenceTimer?.cancel();
    _silenceTimer = Timer(const Duration(seconds: 3), () {
      if (_isListening && _transcription.isNotEmpty) {
        stopListening();
      }
    });
  }

  void _resetSilenceTimer() {
    if (_isListening) {
      _startSilenceTimer();
    }
  }

  void dispose() {
    _silenceTimer?.cancel();
    _transcriptionController.close();
    _listeningController.close();
    _statusController.close();
  }
}
