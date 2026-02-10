import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../providers/providers.dart';
import '../models/job.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/status_badge.dart';
import 'service_order_screen.dart';
import 'work_log_screen.dart';
import 'materials_screen.dart';
import 'job_list_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _currentNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamBg,
      body: SafeArea(
        child: _buildCurrentPage(),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          setState(() {
            _currentNavIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (_currentNavIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return const JobListScreen(showAppBar: false);
      case 2:
        return _buildInvoicesPlaceholder();
      case 3:
        return _buildProfilePlaceholder();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    final activeJob = ref.watch(activeJobProvider);
    final completedCount = ref.watch(completedJobsCountProvider);
    final pendingCount = ref.watch(pendingJobsCountProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting Header
          _buildGreetingHeader(),
          const SizedBox(height: 24),

          // Active Work Order Banner
          if (activeJob != null) ...[
            _buildActiveWorkOrderBanner(activeJob),
            const SizedBox(height: 24),
          ],

          // Quick Actions
          _buildSectionLabel('Quick Actions'),
          const SizedBox(height: 12),
          _buildQuickActionsGrid(activeJob),
          const SizedBox(height: 24),

          // Stats Row
          _buildStatsRow(pendingCount, completedCount),
          const SizedBox(height: 24),

          // Recent Activity
          _buildSectionLabel('Recent Activity'),
          const SizedBox(height: 12),
          _buildRecentActivity(),
        ],
      ),
    );
  }

  Widget _buildGreetingHeader() {
    final now = DateTime.now();
    final greeting = _getGreeting(now.hour);
    final dateFormat = DateFormat('EEEE, MMMM d');

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: GoogleFonts.sourceSerif4(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              dateFormat.format(now),
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primaryOrange,
          child: Text(
            'JD',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textOnDark,
            ),
          ),
        ),
      ],
    );
  }

  String _getGreeting(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _buildActiveWorkOrderBanner(Job job) {
    final elapsed = job.elapsedTime;
    final elapsedStr = elapsed != null
        ? '${elapsed.inHours}h ${elapsed.inMinutes % 60}m'
        : '--';

    return GestureDetector(
      onTap: () => _navigateToServiceOrder(job),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.darkBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge.inProgress(),
                const Spacer(),
                Icon(
                  Icons.chevron_right,
                  color: AppColors.textOnDarkSecondary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'WO #${job.serviceOrderNumber}',
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: AppColors.textOnDarkSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              job.fullAddress,
              style: GoogleFonts.sourceSerif4(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textOnDark,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildTimerBox('Time In', job.startedAt != null
                    ? DateFormat('h:mm a').format(job.startedAt!)
                    : '--:--'),
                const SizedBox(width: 12),
                _buildTimerBox('Elapsed', elapsedStr),
                const SizedBox(width: 12),
                _buildTimerBox(
                  'Limit',
                  job.maintenanceLimit != null
                      ? '\$${job.maintenanceLimit!.toStringAsFixed(0)}'
                      : '--',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerBox(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.darkBgLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 11,
                color: AppColors.textOnDarkSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textOnDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildQuickActionsGrid(Job? activeJob) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        QuickActionCard(
          title: 'Voice Log',
          icon: Icons.mic,
          isPrimary: true,
          onTap: () {
            if (activeJob != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WorkLogScreen(job: activeJob),
                ),
              );
            } else {
              _showNoActiveJobSnackbar();
            }
          },
        ),
        QuickActionCard(
          title: 'Scan Receipt',
          icon: Icons.camera_alt_outlined,
          onTap: () {
            if (activeJob != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MaterialsScreen(job: activeJob),
                ),
              );
            } else {
              _showNoActiveJobSnackbar();
            }
          },
        ),
        QuickActionCard(
          title: 'Manual Entry',
          icon: Icons.edit_note,
          onTap: () {
            if (activeJob != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WorkLogScreen(
                    job: activeJob,
                    startWithVoice: false,
                  ),
                ),
              );
            } else {
              _showNoActiveJobSnackbar();
            }
          },
        ),
        QuickActionCard(
          title: 'View Orders',
          icon: Icons.assignment_outlined,
          onTap: () {
            setState(() {
              _currentNavIndex = 1;
            });
          },
        ),
      ],
    );
  }

  void _showNoActiveJobSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No active work order. Please select a job first.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildStatsRow(int pending, int completed) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Pending',
            pending.toString(),
            AppColors.warningYellow,
            Icons.pending_actions,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Completed',
            completed.toString(),
            AppColors.successGreen,
            Icons.check_circle_outline,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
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
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    final jobsAsync = ref.watch(jobsProvider);

    return jobsAsync.when(
      data: (jobs) {
        final recentJobs = jobs
            .where((j) => j.completedAt != null)
            .toList()
          ..sort((a, b) => (b.completedAt ?? DateTime.now())
              .compareTo(a.completedAt ?? DateTime.now()));

        final displayJobs = recentJobs.take(3).toList();

        if (displayJobs.isEmpty) {
          return Container(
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
                    Icons.history,
                    size: 40,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No recent activity',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: AppColors.whiteBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayJobs.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final job = displayJobs[index];
              return _buildActivityItem(job);
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => const Center(child: Text('Error loading activity')),
    );
  }

  Widget _buildActivityItem(Job job) {
    final timeAgo = job.completedAt != null
        ? _formatTimeAgo(job.completedAt!)
        : '';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.successGreen.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          Icons.check,
          color: AppColors.successGreen,
          size: 20,
        ),
      ),
      title: Text(
        'WO #${job.serviceOrderNumber}',
        style: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        job.issueTitle,
        style: GoogleFonts.outfit(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        timeAgo,
        style: GoogleFonts.outfit(
          fontSize: 12,
          color: AppColors.textTertiary,
        ),
      ),
      onTap: () => _navigateToServiceOrder(job),
    );
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return DateFormat('MMM d').format(date);
    }
  }

  void _navigateToServiceOrder(Job job) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServiceOrderScreen(job: job),
      ),
    );
  }

  Widget _buildInvoicesPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'Invoices',
            style: GoogleFonts.sourceSerif4(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coming soon',
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_outline,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'Profile',
            style: GoogleFonts.sourceSerif4(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coming soon',
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
