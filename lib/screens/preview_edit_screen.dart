import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/job.dart';
import '../models/parsed_timesheet.dart';
import '../models/material_item.dart';
import '../services/llm_service.dart';
import '../services/storage_service.dart';
import '../widgets/material_list_item.dart';

class PreviewEditScreen extends StatefulWidget {
  final Job job;
  final String transcription;

  const PreviewEditScreen({
    super.key,
    required this.job,
    required this.transcription,
  });

  @override
  State<PreviewEditScreen> createState() => _PreviewEditScreenState();
}

class _PreviewEditScreenState extends State<PreviewEditScreen> {
  final LlmService _llmService = LlmService();
  final InMemoryStorageService _storageService = InMemoryStorageService();

  late TextEditingController _descriptionController;
  late TextEditingController _hoursController;
  List<MaterialItem> _materials = [];

  bool _isLoading = true;
  String? _descriptionError;
  String? _hoursError;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController();
    _hoursController = TextEditingController();
    _parseTranscription();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  Future<void> _parseTranscription() async {
    try {
      final parsed = await _llmService.parseTranscription(widget.transcription);
      setState(() {
        _descriptionController.text = parsed.workDescription;
        _hoursController.text = parsed.hours?.toString() ?? '';
        _materials = List.from(parsed.materials);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _descriptionController.text = widget.transcription;
        _isLoading = false;
      });
    }
  }

  bool _validate() {
    bool isValid = true;

    if (_descriptionController.text.trim().isEmpty) {
      setState(() {
        _descriptionError = 'Work description is required';
      });
      isValid = false;
    } else {
      setState(() {
        _descriptionError = null;
      });
    }

    final hours = double.tryParse(_hoursController.text);
    if (_hoursController.text.trim().isEmpty) {
      setState(() {
        _hoursError = 'Hours is required';
      });
      isValid = false;
    } else if (hours == null || hours <= 0) {
      setState(() {
        _hoursError = 'Hours must be greater than zero';
      });
      isValid = false;
    } else {
      setState(() {
        _hoursError = null;
      });
    }

    return isValid;
  }

  void _onSubmit() {
    if (!_validate()) return;

    final timesheet = ParsedTimesheet(
      workDescription: _descriptionController.text.trim(),
      hours: double.parse(_hoursController.text),
      materials: _materials,
    );

    final completedJob = widget.job.copyWith(
      isCompleted: true,
      timesheet: timesheet,
      completedAt: DateTime.now(),
    );

    _storageService.saveCompletedJob(completedJob);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Job submitted successfully!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.pop(context, completedJob);
  }

  void _onReRecord() {
    Navigator.pop(context);
  }

  void _showEditMaterialDialog(int index) {
    final material = _materials[index];
    final itemController = TextEditingController(text: material.item);
    final costController = TextEditingController(
      text: material.cost?.toString() ?? '',
    );
    final vendorController = TextEditingController(text: material.vendor ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Material'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: itemController,
                decoration: const InputDecoration(
                  labelText: 'Item',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: costController,
                decoration: const InputDecoration(
                  labelText: 'Cost (\$)',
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
              TextField(
                controller: vendorController,
                decoration: const InputDecoration(
                  labelText: 'Vendor',
                  border: OutlineInputBorder(),
                ),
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
                _materials[index] = MaterialItem(
                  item: itemController.text,
                  cost: double.tryParse(costController.text),
                  vendor: vendorController.text.isEmpty
                      ? null
                      : vendorController.text,
                );
              });
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddMaterialDialog() {
    final itemController = TextEditingController();
    final costController = TextEditingController();
    final vendorController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Material'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: itemController,
                decoration: const InputDecoration(
                  labelText: 'Item',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: costController,
                decoration: const InputDecoration(
                  labelText: 'Cost (\$)',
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
              TextField(
                controller: vendorController,
                decoration: const InputDecoration(
                  labelText: 'Vendor',
                  border: OutlineInputBorder(),
                ),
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
              if (itemController.text.isNotEmpty) {
                setState(() {
                  _materials.add(
                    MaterialItem(
                      item: itemController.text,
                      cost: double.tryParse(costController.text),
                      vendor: vendorController.text.isEmpty
                          ? null
                          : vendorController.text,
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
    );
  }

  void _deleteMaterial(int index) {
    setState(() {
      _materials.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Processing...')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Parsing your description...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _onReRecord,
        ),
        title: const Text('Review & Submit'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Job context
              _buildJobContext(),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),

              // Work Performed
              _buildWorkPerformedField(),
              const SizedBox(height: 20),

              // Hours
              _buildHoursField(),
              const SizedBox(height: 20),

              // Materials
              _buildMaterialsSection(),
              const SizedBox(height: 32),

              // Re-record button
              OutlinedButton.icon(
                onPressed: _onReRecord,
                icon: const Icon(Icons.mic),
                label: const Text('Re-record'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 12),

              // Submit button
              ElevatedButton.icon(
                onPressed: _onSubmit,
                icon: const Icon(Icons.check),
                label: const Text('Submit'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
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

  Widget _buildWorkPerformedField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Work Performed',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _descriptionController,
          maxLines: 4,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: Colors.grey[50],
            errorText: _descriptionError,
          ),
          onChanged: (_) {
            if (_descriptionError != null) {
              setState(() {
                _descriptionError = null;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildHoursField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hours',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _hoursController,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: Colors.grey[50],
            errorText: _hoursError,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          onChanged: (_) {
            if (_hoursError != null) {
              setState(() {
                _hoursError = null;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildMaterialsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Materials',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              onPressed: _showAddMaterialDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_materials.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'No materials added',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _materials.length,
            itemBuilder: (context, index) {
              return MaterialListItemWidget(
                material: _materials[index],
                onEdit: () => _showEditMaterialDialog(index),
                onDelete: () => _deleteMaterial(index),
              );
            },
          ),
      ],
    );
  }
}
