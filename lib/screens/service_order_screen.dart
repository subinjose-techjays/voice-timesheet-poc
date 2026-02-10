import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../models/job.dart';
import '../widgets/back_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/section_title.dart';
import '../providers/providers.dart';
import 'work_log_screen.dart';

class ServiceOrderScreen extends ConsumerWidget {
  final Job job;

  const ServiceOrderScreen({super.key, required this.job});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.creamBg,
      body: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'WO #${job.serviceOrderNumber}',
              subtitle: job.issueTitle,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status Bar
                    _buildStatusBar(),
                    const SizedBox(height: 24),

                    // Vendor Info Card
                    _buildVendorCard(),
                    const SizedBox(height: 24),

                    // Customer Contacts
                    _buildCustomerContacts(),
                    const SizedBox(height: 24),

                    // Property Details
                    _buildPropertyDetails(),
                    const SizedBox(height: 24),

                    // Issue Card
                    _buildIssueCard(),

                    // Work Log Summary (for completed jobs)
                    if (job.isCompleted && job.timesheet != null) ...[
                      const SizedBox(height: 24),
                      _buildWorkLogSummary(),
                    ],

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            // Start Work Log Button
            _buildStartWorkLogButton(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.whiteBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          job.isCompleted
              ? StatusBadge.completed()
              : job.isInProgress
                  ? StatusBadge.inProgress()
                  : const StatusBadge(
                      label: 'PENDING',
                      type: BadgeType.custom,
                      customColor: AppColors.warningYellow,
                    ),
          const Spacer(),
          if (job.startedAt != null) ...[
            Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              'Started ${DateFormat('h:mm a').format(job.startedAt!)}',
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVendorCard() {
    final vendor = job.vendor;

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
          Text(
            'VENDOR',
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.business,
                  color: AppColors.primaryOrange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vendor?.name ?? 'Property Management Co.',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (vendor?.phone != null)
                      Text(
                        vendor!.phone!,
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.phone, color: AppColors.primaryOrange),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerContacts() {
    final contacts = job.customerContacts ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Customer Contacts',
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.whiteBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: contacts.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.person_outline, color: AppColors.textTertiary),
                      const SizedBox(width: 12),
                      Text(
                        'No contacts available',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: contacts.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.creamBg,
                        child: Text(
                          contact.name.isNotEmpty
                              ? contact.name[0].toUpperCase()
                              : '?',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      title: Text(
                        contact.name,
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: contact.role != null
                          ? Text(
                              contact.role!,
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            )
                          : null,
                      trailing: contact.phone != null
                          ? IconButton(
                              icon: Icon(Icons.phone, color: AppColors.primaryOrange),
                              onPressed: () {},
                            )
                          : null,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPropertyDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Property Details',
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.whiteBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _buildDetailRow('Address', job.fullAddress),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem(
                      'Unit',
                      job.unitNumber.isNotEmpty ? job.unitNumber : '--',
                    ),
                  ),
                  Expanded(
                    child: _buildDetailItem(
                      'Type',
                      job.propertyDetails?.propertyType ?? 'Residential',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem(
                      'Maint. Limit',
                      job.maintenanceLimit != null
                          ? '\$${job.maintenanceLimit!.toStringAsFixed(0)}'
                          : '\$500',
                    ),
                  ),
                  Expanded(
                    child: _buildDetailItem(
                      'Occupied',
                      job.propertyDetails?.isOccupied ?? true ? 'Yes' : 'No',
                    ),
                  ),
                ],
              ),
              if (job.propertyDetails?.accessCode != null ||
                  job.propertyDetails?.gateCode != null) ...[
                const Divider(height: 24),
                Row(
                  children: [
                    if (job.propertyDetails?.accessCode != null)
                      Expanded(
                        child: _buildDetailItem(
                          'Access Code',
                          job.propertyDetails!.accessCode!,
                        ),
                      ),
                    if (job.propertyDetails?.gateCode != null)
                      Expanded(
                        child: _buildDetailItem(
                          'Gate Code',
                          job.propertyDetails!.gateCode!,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: AppColors.textTertiary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildIssueCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Issue',
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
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
                  if (job.issueCategory != null)
                    StatusBadge.category(job.issueCategory!),
                  if (job.jobType != null) ...[
                    const SizedBox(width: 8),
                    StatusBadge(
                      label: job.jobType!.toUpperCase(),
                      type: BadgeType.custom,
                      customColor: AppColors.infoBlue,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Text(
                job.issueTitle,
                style: GoogleFonts.sourceSerif4(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (job.issueDescription != null) ...[
                const SizedBox(height: 8),
                Text(
                  job.issueDescription!,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWorkLogSummary() {
    final timesheet = job.timesheet!;
    final totalMaterialsCost = timesheet.materials.fold<double>(
      0,
      (sum, item) => sum + (item.cost ?? 0),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Work Log Summary',
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.successGreen.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.successGreen.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Completed badge and date
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.successGreen,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'COMPLETED',
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textOnDark,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (job.completedAt != null)
                    Text(
                      _formatDate(job.completedAt!),
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Hours row
              Row(
                children: [
                  Icon(Icons.access_time, size: 18, color: AppColors.primaryOrange),
                  const SizedBox(width: 8),
                  Text(
                    'Hours Worked:',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    timesheet.hours != null
                        ? '${timesheet.hours!.toStringAsFixed(1)} hrs'
                        : '--',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),

              // Materials row
              if (timesheet.materials.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.shopping_cart_outlined, size: 18, color: AppColors.infoBlue),
                    const SizedBox(width: 8),
                    Text(
                      'Materials (${timesheet.materials.length}):',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '\$${totalMaterialsCost.toStringAsFixed(2)}',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],

              // Work description
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),
              Text(
                'WORK DESCRIPTION',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                timesheet.workDescription.isNotEmpty
                    ? timesheet.workDescription
                    : 'No description provided',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: timesheet.workDescription.isNotEmpty
                      ? AppColors.textPrimary
                      : AppColors.textTertiary,
                  height: 1.5,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),

              // Materials list (show first 3)
              if (timesheet.materials.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 16),
                Text(
                  'MATERIALS USED',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                ...timesheet.materials.take(3).map((material) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              material.item,
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            material.cost != null
                                ? '\$${material.cost!.toStringAsFixed(2)}'
                                : '--',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    )),
                if (timesheet.materials.length > 3)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '+${timesheet.materials.length - 3} more items',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Widget _buildStartWorkLogButton(BuildContext context, WidgetRef ref) {
    final isCompleted = job.isCompleted;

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
            onPressed: () async {
              // Mark job as started if not already (for new jobs)
              if (!isCompleted && job.startedAt == null) {
                final updatedJob = job.copyWith(startedAt: DateTime.now());
                await ref.read(jobsProvider.notifier).updateJob(updatedJob);
              }

              if (context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WorkLogScreen(job: job),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isCompleted
                  ? AppColors.successGreen
                  : AppColors.primaryOrange,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isCompleted) ...[
                  const Icon(Icons.visibility, color: AppColors.textOnDark, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(
                  isCompleted ? 'View Work Log' : 'Start Work Log',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOnDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
