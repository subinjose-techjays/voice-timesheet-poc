import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_colors.dart';
import '../models/job.dart';
import '../models/material_item.dart';
import '../models/receipt.dart';
import '../widgets/back_header.dart';
import '../widgets/field_label.dart';
import '../widgets/section_title.dart';
import '../providers/providers.dart';
import '../services/openai_service.dart';

class MaterialsScreen extends ConsumerStatefulWidget {
  final Job job;

  const MaterialsScreen({super.key, required this.job});

  @override
  ConsumerState<MaterialsScreen> createState() => _MaterialsScreenState();
}

class _MaterialsScreenState extends ConsumerState<MaterialsScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final OpenAIService _openAIService = OpenAIService();
  final _uuid = const Uuid();
  bool _isScanning = false;
  Receipt? _scannedReceipt;
  ReceiptParseResult? _parsedReceipt;

  @override
  Widget build(BuildContext context) {
    final materials = ref.watch(materialsProvider);
    final receipts = ref.watch(receiptsProvider);
    final totalCost = ref.watch(totalMaterialsCostProvider);

    return Scaffold(
      backgroundColor: AppColors.creamBg,
      body: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'Materials & Receipts',
              subtitle: 'WO #${widget.job.serviceOrderNumber}',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Scan Receipt Banner
                    _buildScanReceiptBanner(),
                    const SizedBox(height: 24),

                    // Receipt Preview (if scanned)
                    if (_scannedReceipt != null) ...[
                      _buildReceiptPreview(),
                      const SizedBox(height: 24),
                    ],

                    // Materials List
                    _buildMaterialsSection(materials, totalCost),
                    const SizedBox(height: 24),

                    // Receipts List
                    _buildReceiptsSection(receipts),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            _buildSaveButton(totalCost),
          ],
        ),
      ),
    );
  }

  Widget _buildScanReceiptBanner() {
    return GestureDetector(
      onTap: _isScanning ? null : _scanReceipt,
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
                color: AppColors.primaryOrange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _isScanning
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.textOnDark,
                      ),
                    )
                  : const Icon(
                      Icons.camera_alt,
                      color: AppColors.textOnDark,
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isScanning ? 'Scanning...' : 'Scan Receipt',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textOnDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'AI reads receipt and auto-fills items',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: AppColors.textOnDarkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (_scannedReceipt != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.successGreen,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Scanned',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOnDark,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _scanReceipt() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    setState(() {
      _isScanning = true;
    });

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        // Parse receipt using AI Vision
        final parsed = await _openAIService.parseReceiptImage(image.path);

        setState(() {
          _parsedReceipt = parsed;
        });

        // Create receipt with parsed data
        final receipt = Receipt(
          id: _uuid.v4(),
          imagePath: image.path,
          capturedAt: DateTime.now(),
          vendor: parsed.vendor,
          amount: parsed.total,
        );

        setState(() {
          _scannedReceipt = receipt;
        });

        // Add to receipts provider
        ref.read(receiptsProvider.notifier).addReceipt(receipt);

        // Add materials from parsed receipt items
        for (final item in parsed.items) {
          ref.read(materialsProvider.notifier).addMaterial(
                MaterialItem(
                  item: item.name,
                  cost: item.price * item.quantity,
                  vendor: parsed.vendor,
                ),
              );
        }

        if (mounted && parsed.items.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${parsed.items.length} item${parsed.items.length > 1 ? 's' : ''} extracted from receipt'),
              backgroundColor: AppColors.successGreen,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error scanning receipt: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        _isScanning = false;
      });
    }
  }

  Widget _buildReceiptPreview() {
    if (_scannedReceipt == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.whiteBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.store,
                  color: AppColors.primaryOrange,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _scannedReceipt!.vendor ?? 'Store',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (_parsedReceipt?.address != null)
                      Text(
                        _parsedReceipt!.address!,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (_parsedReceipt?.receiptNumber != null)
                      Text(
                        'Receipt #${_parsedReceipt!.receiptNumber}',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${_scannedReceipt!.amount?.toStringAsFixed(2) ?? '0.00'}',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                  if (_parsedReceipt?.date != null)
                    Text(
                      _parsedReceipt!.date!,
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Show extracted line items
          if (_parsedReceipt != null && _parsedReceipt!.items.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Text(
              'EXTRACTED ITEMS',
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            ...(_parsedReceipt!.items.take(5).map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.quantity > 1 ? '${item.quantity}x ' : ''}${item.name}',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ))),
            if (_parsedReceipt!.items.length > 5)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '+${_parsedReceipt!.items.length - 5} more items',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            if (_parsedReceipt!.tax != null && _parsedReceipt!.tax! > 0) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tax',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '\$${_parsedReceipt!.tax!.toStringAsFixed(2)}',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ],

          const SizedBox(height: 16),
          // Attached photo preview
          if (_scannedReceipt!.imagePath.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(_scannedReceipt!.imagePath),
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMaterialsSection(List<MaterialItem> materials, double totalCost) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Materials',
          padding: EdgeInsets.zero,
          action: TextButton.icon(
            onPressed: _addMaterial,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Item'),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.whiteBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: materials.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 40,
                          color: AppColors.textTertiary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No materials added',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: materials.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final material = materials[index];
                        return ListTile(
                          title: Text(
                            material.item,
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          subtitle: material.vendor != null
                              ? Text(
                                  material.vendor!,
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                )
                              : null,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                material.cost != null
                                    ? '\$${material.cost!.toStringAsFixed(2)}'
                                    : '--',
                                style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _editMaterial(index, material);
                                  } else if (value == 'delete') {
                                    ref.read(materialsProvider.notifier).removeMaterial(index);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '\$${totalCost.toStringAsFixed(2)}',
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  void _addMaterial() {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel(label: 'ITEM NAME'),
              TextField(
                controller: itemController,
                decoration: const InputDecoration(
                  hintText: 'e.g., PVC Pipe',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              const FieldLabel(label: 'COST'),
              TextField(
                controller: costController,
                decoration: const InputDecoration(
                  hintText: '0.00',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
              ),
              const SizedBox(height: 12),
              const FieldLabel(label: 'VENDOR (OPTIONAL)'),
              TextField(
                controller: vendorController,
                decoration: const InputDecoration(
                  hintText: 'e.g., Home Depot',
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
                ref.read(materialsProvider.notifier).addMaterial(
                      MaterialItem(
                        item: itemController.text,
                        cost: double.tryParse(costController.text),
                        vendor: vendorController.text.isNotEmpty
                            ? vendorController.text
                            : null,
                      ),
                    );
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editMaterial(int index, MaterialItem material) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel(label: 'ITEM NAME'),
              TextField(
                controller: itemController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              const FieldLabel(label: 'COST'),
              TextField(
                controller: costController,
                decoration: const InputDecoration(
                  prefixText: '\$ ',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
              ),
              const SizedBox(height: 12),
              const FieldLabel(label: 'VENDOR (OPTIONAL)'),
              TextField(
                controller: vendorController,
                decoration: const InputDecoration(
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
              ref.read(materialsProvider.notifier).updateMaterial(
                    index,
                    MaterialItem(
                      item: itemController.text,
                      cost: double.tryParse(costController.text),
                      vendor: vendorController.text.isNotEmpty
                          ? vendorController.text
                          : null,
                    ),
                  );
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptsSection(List<Receipt> receipts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Attached Receipts',
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 12),
        receipts.isEmpty
            ? Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.whiteBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 40,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No receipts attached',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemCount: receipts.length,
                itemBuilder: (context, index) {
                  final receipt = receipts[index];
                  return _buildReceiptCard(receipt, index);
                },
              ),
      ],
    );
  }

  Widget _buildReceiptCard(Receipt receipt, int index) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
              child: Image.file(
                File(receipt.imagePath),
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        receipt.vendor ?? 'Receipt',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (receipt.amount != null)
                        Text(
                          '\$${receipt.amount!.toStringAsFixed(2)}',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: AppColors.primaryOrange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: AppColors.errorRed,
                  onPressed: () {
                    ref.read(receiptsProvider.notifier).removeReceipt(index);
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(double totalCost) {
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
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Materials Cost',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '\$${totalCost.toStringAsFixed(2)}',
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryOrange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Save Materials',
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
}
