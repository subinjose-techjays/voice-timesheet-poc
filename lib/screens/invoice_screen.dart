import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../models/job.dart';
import '../models/invoice.dart';
import '../widgets/back_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/section_title.dart';

class InvoiceScreen extends ConsumerWidget {
  final Job job;
  final Invoice? invoice;

  const InvoiceScreen({
    super.key,
    required this.job,
    this.invoice,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Create a mock invoice if not provided
    final inv = invoice ?? _createMockInvoice();

    return Scaffold(
      backgroundColor: AppColors.creamBg,
      body: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'Invoice',
              subtitle: '#${inv.invoiceNumber}',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status Banner
                    _buildStatusBanner(inv),
                    const SizedBox(height: 24),

                    // Bill To / Invoice Info Card
                    _buildBillToCard(inv),
                    const SizedBox(height: 24),

                    // Job Address
                    _buildJobAddressCard(inv),
                    const SizedBox(height: 24),

                    // Service Details
                    _buildServiceDetails(inv),
                    const SizedBox(height: 24),

                    // Totals Card
                    _buildTotalsCard(inv),
                    const SizedBox(height: 24),

                    // Contact Info
                    _buildContactInfo(inv),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Invoice _createMockInvoice() {
    final laborAmount = (job.timesheet?.hours ?? 2.0) * 85;
    final materialsAmount = job.timesheet?.materials.fold<double>(
          0,
          (sum, item) => sum + (item.cost ?? 0),
        ) ??
        0;
    final total = laborAmount + materialsAmount;

    return Invoice(
      invoiceNumber: 'INV-${job.serviceOrderNumber}',
      serviceOrderNumber: job.serviceOrderNumber,
      billToName: job.vendor?.name ?? 'Property Management Co.',
      billToAddress: job.vendor?.address ?? '123 Main St, Suite 100',
      jobAddress: job.fullAddress,
      invoiceDate: job.completedAt ?? DateTime.now(),
      dueDate: (job.completedAt ?? DateTime.now()).add(const Duration(days: 30)),
      totalAmount: total,
      paidAmount: 0,
      isPaid: false,
      contactPhone: '(555) 123-4567',
      contactEmail: 'billing@techservice.com',
    );
  }

  Widget _buildStatusBanner(Invoice inv) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: inv.isPaid
            ? AppColors.successGreen.withValues(alpha: 0.15)
            : AppColors.errorRed.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: inv.isPaid
              ? AppColors.successGreen.withValues(alpha: 0.3)
              : AppColors.errorRed.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            inv.isPaid ? Icons.check_circle : Icons.pending,
            color: inv.isPaid ? AppColors.successGreen : AppColors.errorRed,
          ),
          const SizedBox(width: 12),
          Text(
            inv.isPaid ? 'Payment Received' : 'Payment Pending',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: inv.isPaid ? AppColors.successGreen : AppColors.errorRed,
            ),
          ),
          const Spacer(),
          inv.isPaid ? StatusBadge.paid() : StatusBadge.unpaid(),
        ],
      ),
    );
  }

  Widget _buildBillToCard(Invoice inv) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.whiteBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BILL TO',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  inv.billToName,
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (inv.billToAddress != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    inv.billToAddress!,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.creamBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'INVOICE #',
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  inv.invoiceNumber,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'DATE',
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('MMM d, yyyy').format(inv.invoiceDate),
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobAddressCard(Invoice inv) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.whiteBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.infoBlue.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.location_on,
              color: AppColors.infoBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'JOB ADDRESS',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  inv.jobAddress,
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceDetails(Invoice inv) {
    final laborAmount = (job.timesheet?.hours ?? 2.0) * 85;
    final materialsAmount = job.timesheet?.materials.fold<double>(
          0,
          (sum, item) => sum + (item.cost ?? 0),
        ) ??
        0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: 'Service Details', padding: EdgeInsets.zero),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.whiteBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              // Header row
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.creamBg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(11),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'DESCRIPTION',
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'AMOUNT',
                        textAlign: TextAlign.right,
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Service row
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (job.issueCategory != null) ...[
                          StatusBadge.category(job.issueCategory!),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          DateFormat('MMM d').format(inv.invoiceDate),
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.creamBg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'JD',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      job.timesheet?.workDescription ?? job.issueTitle,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Labor row
              _buildLineItem(
                'Labor (${job.timesheet?.hours?.toStringAsFixed(1) ?? '2.0'} hrs @ \$85/hr)',
                laborAmount,
              ),
              if (materialsAmount > 0) ...[
                const Divider(height: 1),
                _buildLineItem('Reimbursable Expenses', materialsAmount),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLineItem(String description, double amount) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              description,
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalsCard(Invoice inv) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.darkBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildTotalRow('Subtotal', inv.totalAmount, false),
          const SizedBox(height: 12),
          _buildTotalRow('Payments/Credits', -inv.paidAmount, false),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: AppColors.darkBgMedium),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'BALANCE DUE',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: AppColors.textOnDarkSecondary,
                ),
              ),
              Text(
                '\$${inv.balanceDue.toStringAsFixed(2)}',
                style: GoogleFonts.sourceSerif4(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textOnDark,
                ),
              ),
            ],
          ),
          if (inv.dueDate != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Due ${DateFormat('MMM d, yyyy').format(inv.dueDate!)}',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: AppColors.textOnDarkSecondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, double amount, bool isBold) {
    final isNegative = amount < 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            color: AppColors.textOnDarkSecondary,
          ),
        ),
        Text(
          '${isNegative ? '-' : ''}\$${amount.abs().toStringAsFixed(2)}',
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            color: isNegative ? AppColors.successGreen : AppColors.textOnDark,
          ),
        ),
      ],
    );
  }

  Widget _buildContactInfo(Invoice inv) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.whiteBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          if (inv.contactPhone != null) ...[
            Expanded(
              child: Row(
                children: [
                  Icon(Icons.phone, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    inv.contactPhone!,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (inv.contactEmail != null) ...[
            Expanded(
              child: Row(
                children: [
                  Icon(Icons.email, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      inv.contactEmail!,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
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
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Edit invoice coming soon')),
                  );
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit Invoice'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Share PDF coming soon')),
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text('Share PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryOrange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
