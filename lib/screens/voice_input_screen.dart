import 'dart:async';
import 'package:flutter/material.dart';
import '../models/job.dart';
import '../services/speech_service.dart';
import 'preview_edit_screen.dart';

class VoiceInputScreen extends StatefulWidget {
  final Job job;

  const VoiceInputScreen({super.key, required this.job});

  @override
  State<VoiceInputScreen> createState() => _VoiceInputScreenState();
}

class _VoiceInputScreenState extends State<VoiceInputScreen>
    with SingleTickerProviderStateMixin {
  final SpeechService _speechService = SpeechService();
  final TextEditingController _transcriptionController =
      TextEditingController();
  bool _isRecording = false;
  bool _showManualInput = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  StreamSubscription<bool>? _listeningSubscription;
  StreamSubscription<String>? _transcriptionSubscription;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _listeningSubscription = _speechService.listeningStream.listen((
      isListening,
    ) {
      setState(() {
        _isRecording = isListening;
      });
      if (isListening) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.reset();
        // Navigate to preview if we have transcription
        if (_transcriptionController.text.isNotEmpty) {
          _navigateToPreview();
        }
      }
    });

    _transcriptionSubscription = _speechService.transcriptionStream.listen((
      text,
    ) {
      setState(() {
        _transcriptionController.text = text;
      });
    });
  }

  @override
  void dispose() {
    _listeningSubscription?.cancel();
    _transcriptionSubscription?.cancel();
    _pulseController.dispose();
    _transcriptionController.dispose();
    _speechService.dispose();
    super.dispose();
  }

  void _toggleRecording() async {
    if (_isRecording) {
      _speechService.stopListening();
    } else {
      final started = await _speechService.startListening();
      if (!started && mounted) {
        // Show manual input fallback
        setState(() {
          _showManualInput = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Speech recognition not available. Please type your description.',
            ),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _navigateToPreview() async {
    final transcription = _transcriptionController.text.trim();
    if (transcription.isEmpty) return;

    final result = await Navigator.push<Job>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PreviewEditScreen(job: widget.job, transcription: transcription),
      ),
    );

    if (result != null && result.isCompleted && mounted) {
      Navigator.pop(context, result);
    }
  }

  void _onManualSubmit() {
    final text = _transcriptionController.text.trim();
    if (text.isNotEmpty) {
      _navigateToPreview();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Record Work'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Job context
              _buildJobContext(),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 24),

              // Voice input section
              _buildVoiceInputSection(),

              // Transcription display
              if (_transcriptionController.text.isNotEmpty ||
                  _showManualInput) ...[
                const SizedBox(height: 24),
                _buildTranscriptionField(),
              ],

              // Prompt reminders
              const SizedBox(height: 24),
              _buildPromptReminders(),

              // Example phrase
              const SizedBox(height: 16),
              _buildExamplePhrase(),

              // Manual submit button (when using text input)
              if (_showManualInput &&
                  _transcriptionController.text.isNotEmpty) ...[
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _onManualSubmit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Continue to Preview'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJobContext() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${widget.job.serviceOrderNumber} - ${widget.job.issueTitle}',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          widget.job.fullAddress,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildVoiceInputSection() {
    return Column(
      children: [
        Text(
          'Tap and describe your work',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 24),
        // Microphone button
        GestureDetector(
          onTap: _toggleRecording,
          child: AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _isRecording ? _pulseAnimation.value : 1.0,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isRecording
                        ? Colors.red
                        : Theme.of(context).colorScheme.primary,
                    boxShadow: [
                      BoxShadow(
                        color:
                            (_isRecording
                                    ? Colors.red
                                    : Theme.of(context).colorScheme.primary)
                                .withValues(alpha: 0.4),
                        blurRadius: _isRecording ? 20 : 10,
                        spreadRadius: _isRecording ? 5 : 2,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.mic, color: Colors.white, size: 40),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _isRecording ? 'Tap to stop' : 'Tap to speak',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildTranscriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transcription',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _transcriptionController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: _showManualInput
                ? 'Type what you did, how long it took, and any materials used...'
                : 'Your speech will appear here...',
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          enabled: _showManualInput || !_isRecording,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildPromptReminders() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Colors.amber[700], size: 20),
              const SizedBox(width: 8),
              Text(
                'Remember to mention:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.amber[900],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildReminderItem('What you did'),
          _buildReminderItem('How long it took'),
          _buildReminderItem('Any parts or materials'),
        ],
      ),
    );
  }

  Widget _buildReminderItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 28, bottom: 4),
      child: Row(
        children: [
          const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(text),
        ],
      ),
    );
  }

  Widget _buildExamplePhrase() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Example:',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            '"Replaced the garbage disposal, took about 2 hours, bought a new Insinkerator at Home Depot for 89 dollars"',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }
}
