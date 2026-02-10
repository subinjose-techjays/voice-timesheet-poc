import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_colors.dart';
import '../models/job.dart';
import '../models/parsed_timesheet.dart';
import '../widgets/field_label.dart';
import '../widgets/field_box.dart';
import '../widgets/section_title.dart';
import '../providers/providers.dart';
import '../services/speech_service.dart';
import '../services/openai_service.dart';
import 'materials_screen.dart';

class WorkLogScreen extends ConsumerStatefulWidget {
  final Job job;
  final bool startWithVoice;

  const WorkLogScreen({
    super.key,
    required this.job,
    this.startWithVoice = true,
  });

  @override
  ConsumerState<WorkLogScreen> createState() => _WorkLogScreenState();
}

class _WorkLogScreenState extends ConsumerState<WorkLogScreen> {
  final SpeechService _speechService = SpeechService();
  final OpenAIService _openAIService = OpenAIService();
  final _uuid = const Uuid();

  // Form controllers
  late TextEditingController _descriptionController;
  late TextEditingController _hoursController;

  // State
  bool _isRecording = false;
  bool _isProcessing = false;
  int _recordingDuration = 0;
  bool _isEditing = false;

  final List<WorkItemEntry> _workItems = [];

  StreamSubscription<int>? _durationSubscription;

  bool get _isViewMode => widget.job.isCompleted && !_isEditing;

  @override
  void initState() {
    super.initState();
    _initControllers();
    _setupSubscriptions();
    _loadExistingData();
  }

  void _initControllers() {
    _descriptionController = TextEditingController();
    _hoursController = TextEditingController();
  }

  void _loadExistingData() {
    final timesheet = widget.job.timesheet;

    // Always clear materials and receipts first for this job
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final materialsNotifier = ref.read(materialsProvider.notifier);
        final receiptsNotifier = ref.read(receiptsProvider.notifier);

        // Clear previous data
        materialsNotifier.clear();
        receiptsNotifier.clear();

        // Load existing data if available (for completed jobs)
        if (timesheet != null) {
          _descriptionController.text = timesheet.workDescription;
          if (timesheet.hours != null) {
            _hoursController.text = timesheet.hours!.toStringAsFixed(1);
          }

          for (final material in timesheet.materials) {
            materialsNotifier.addMaterial(material);
          }

          for (final receipt in timesheet.receipts) {
            receiptsNotifier.addReceipt(receipt);
          }
        }
      }
    });
  }

  void _setupSubscriptions() {
    _durationSubscription = _speechService.durationStream.listen((duration) {
      if (mounted) {
        setState(() {
          _recordingDuration = duration;
        });
      }
    });
  }

  @override
  void dispose() {
    _durationSubscription?.cancel();
    _descriptionController.dispose();
    _hoursController.dispose();
    _speechService.dispose();
    super.dispose();
  }

  double? get _totalHours {
    final text = _hoursController.text.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Completed status banner (view mode)
                    if (widget.job.isCompleted && !_isEditing) ...[
                      _buildCompletedBanner(),
                      const SizedBox(height: 24),
                    ],

                    // Voice Input Banner (only when not in view mode)
                    if (!_isViewMode) ...[
                      _buildVoiceInputBanner(),
                      const SizedBox(height: 24),
                    ],

                    // Time Tracking Section (simplified)
                    _buildTimeTrackingSection(),
                    const SizedBox(height: 24),

                    // Work Performed Section
                    _buildWorkPerformedSection(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.whiteBg,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isViewMode ? 'Work Log Details' : 'Work Log',
                  style: GoogleFonts.sourceSerif4(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'WO #${widget.job.serviceOrderNumber}',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (_isViewMode)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
              icon: const Icon(Icons.edit, size: 18),
              label: const Text('Edit'),
            ),
        ],
      ),
    );
  }

  Widget _buildCompletedBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.successGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.successGreen.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.successGreen,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.check,
              color: AppColors.textOnDark,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Work Completed',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.successGreen,
                  ),
                ),
                if (widget.job.completedAt != null)
                  Text(
                    'Completed on ${_formatDate(widget.job.completedAt!)}',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year} at ${date.hour % 12 == 0 ? 12 : date.hour % 12}:${date.minute.toString().padLeft(2, '0')} ${date.hour >= 12 ? 'PM' : 'AM'}';
  }

  Widget _buildVoiceInputBanner() {
    return GestureDetector(
      onTap: _isRecording ? _stopRecording : _startRecording,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.darkBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _isRecording
                    ? AppColors.recordingRed
                    : AppColors.primaryOrange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _isProcessing
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.textOnDark,
                      ),
                    )
                  : Icon(
                      _isRecording ? Icons.stop : Icons.mic,
                      color: AppColors.textOnDark,
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isRecording
                        ? 'Recording... ${_speechService.formatDuration(_recordingDuration)}'
                        : _isProcessing
                        ? 'Processing...'
                        : 'Tap to voice record',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textOnDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'AI will auto-fill all fields below',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: AppColors.textOnDarkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (_isRecording)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.recordingRed,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.textOnDark,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'REC',
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textOnDark,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _startRecording() async {
    setState(() {
      _recordingDuration = 0;
    });

    final started = await _speechService.startListening();
    if (started && mounted) {
      setState(() {
        _isRecording = true;
      });
    }
  }

  Future<void> _stopRecording() async {
    setState(() {
      _isRecording = false;
      _isProcessing = true;
    });

    final audioPath = await _speechService.stopListening();

    if (audioPath != null) {
      try {
        final transcription = await _openAIService.transcribeAudio(audioPath);
        final parsed = await _openAIService.parseTranscription(transcription);

        if (mounted) {
          setState(() {
            _descriptionController.text = parsed.workDescription;
            // Auto-fill hours from AI transcription if available
            if (parsed.hours != null) {
              _hoursController.text = parsed.hours!.toStringAsFixed(1);
            }
          });

          // Add materials to the materials provider with their costs
          if (parsed.materials.isNotEmpty) {
            final materialsNotifier = ref.read(materialsProvider.notifier);
            for (final material in parsed.materials) {
              materialsNotifier.addMaterial(material);
            }
            // Show confirmation of materials added
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${parsed.materials.length} material${parsed.materials.length > 1 ? 's' : ''} added from voice',
                  ),
                  backgroundColor: AppColors.successGreen,
                ),
              );
            }
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error processing audio: $e'),
              backgroundColor: AppColors.errorRed,
            ),
          );
        }
      }
    }

    if (mounted) {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Widget _buildTimeTrackingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: 'Time & Hours', padding: EdgeInsets.zero),
        const SizedBox(height: 16),

        // Hours input with highlight box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primaryOrange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primaryOrange.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FieldLabel(
                        label: 'TOTAL HOURS',
                        showAiBadge: !_isViewMode,
                      ),
                      const SizedBox(height: 4),
                      if (!_isViewMode)
                        Text(
                          'Enter hours or use voice to auto-fill',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  _isViewMode
                      ? Text(
                          '${_hoursController.text.isNotEmpty ? _hoursController.text : '0'} hrs',
                          style: GoogleFonts.outfit(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryOrange,
                          ),
                        )
                      : SizedBox(
                          width: 100,
                          child: TextField(
                            controller: _hoursController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryOrange,
                            ),
                            decoration: InputDecoration(
                              hintText: '0.0',
                              hintStyle: GoogleFonts.outfit(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryOrange.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                              suffixText: 'hrs',
                              suffixStyle: GoogleFonts.outfit(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primaryOrange,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d*'),
                              ),
                            ],
                          ),
                        ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWorkPerformedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Work Performed',
          padding: EdgeInsets.zero,
          action: _isViewMode
              ? null
              : TextButton.icon(
                  onPressed: _addWorkItem,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                ),
        ),
        const SizedBox(height: 12),

        // Description field
        FieldLabel(label: 'DESCRIPTION', showAiBadge: !_isViewMode),
        _isViewMode
            ? Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.whiteBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  _descriptionController.text.isNotEmpty
                      ? _descriptionController.text
                      : 'No description',
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    color: _descriptionController.text.isNotEmpty
                        ? AppColors.textPrimary
                        : AppColors.textTertiary,
                    height: 1.5,
                  ),
                ),
              )
            : FieldBoxInput(
                controller: _descriptionController,
                hint: 'Describe the work performed...',
                maxLines: 3,
              ),
        const SizedBox(height: 16),

        // Materials summary with total amount
        _buildMaterialsSummary(),
      ],
    );
  }

  Widget _buildMaterialsSummary() {
    final materials = ref.watch(materialsProvider);
    final totalAmount = materials.fold<double>(
      0,
      (sum, item) => sum + (item.cost ?? 0),
    );

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MaterialsScreen(job: widget.job),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.whiteBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.infoBlue.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.receipt_long, color: AppColors.infoBlue),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Materials & Receipts',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    materials.isEmpty
                        ? 'Tap to add materials'
                        : '${materials.length} item${materials.length != 1 ? 's' : ''} added',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (totalAmount > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.successGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '\$${totalAmount.toStringAsFixed(2)}',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.successGreen,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(Icons.chevron_right, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }

  void _addWorkItem() {
    final descController = TextEditingController();
    final hoursController = TextEditingController();
    bool hasMaterial = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Work Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hoursController,
                  decoration: const InputDecoration(
                    labelText: 'Hours',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  title: const Text('Includes Materials'),
                  value: hasMaterial,
                  onChanged: (value) {
                    setDialogState(() {
                      hasMaterial = value ?? false;
                    });
                  },
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (descController.text.isNotEmpty) {
                  setState(() {
                    _workItems.add(
                      WorkItemEntry(
                        id: _uuid.v4(),
                        description: descController.text,
                        hours: double.tryParse(hoursController.text),
                        hasMaterial: hasMaterial,
                      ),
                    );
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _editWorkItem(int index) {
    final item = _workItems[index];
    final descController = TextEditingController(text: item.description);
    final hoursController = TextEditingController(
      text: item.hours?.toString() ?? '',
    );
    bool hasMaterial = item.hasMaterial;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Work Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hoursController,
                  decoration: const InputDecoration(
                    labelText: 'Hours',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  title: const Text('Includes Materials'),
                  value: hasMaterial,
                  onChanged: (value) {
                    setDialogState(() {
                      hasMaterial = value ?? false;
                    });
                  },
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _workItems[index] = WorkItemEntry(
                    id: item.id,
                    description: descController.text,
                    hours: double.tryParse(hoursController.text),
                    hasMaterial: hasMaterial,
                  );
                });
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteWorkItem(int index) {
    setState(() {
      _workItems.removeAt(index);
    });
  }

  Widget _buildBottomButton() {
    // In view mode (completed, not editing), show Edit button
    if (_isViewMode) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.whiteBg,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowMedium,
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
              icon: const Icon(Icons.edit, color: AppColors.textOnDark),
              label: Text(
                'Edit Work Log',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textOnDark,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryOrange,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
      );
    }

    // In edit mode for completed job, show Save Changes
    if (widget.job.isCompleted && _isEditing) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.whiteBg,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowMedium,
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _isEditing = false;
                    });
                    // Reload original data
                    _loadExistingData();
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.successGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    'Save Changes',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textOnDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // New job - show Submit button
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.whiteBg,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _submitWorkLog,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.successGreen,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              'Submit Work Log',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textOnDark,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitWorkLog() async {
    if (_descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a work description'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final timesheet = ParsedTimesheet(
      workDescription: _descriptionController.text.trim(),
      hours: _totalHours,
      materials: ref.read(materialsProvider),
      receipts: ref.read(receiptsProvider),
    );

    final completedJob = widget.job.copyWith(
      isCompleted: true,
      timesheet: timesheet,
      completedAt: DateTime.now(),
      pendingSync: true,
    );

    await ref.read(jobsProvider.notifier).updateJob(completedJob);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Work log submitted successfully!'),
          backgroundColor: AppColors.successGreen,
        ),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _saveChanges() async {
    if (_descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a work description'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final timesheet = ParsedTimesheet(
      workDescription: _descriptionController.text.trim(),
      hours: _totalHours,
      materials: ref.read(materialsProvider),
      receipts: ref.read(receiptsProvider),
    );

    final updatedJob = widget.job.copyWith(
      timesheet: timesheet,
      pendingSync: true,
    );

    await ref.read(jobsProvider.notifier).updateJob(updatedJob);

    if (mounted) {
      setState(() {
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Work log updated successfully!'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    }
  }
}
