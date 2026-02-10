import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../models/job.dart';
import '../providers/providers.dart';
import '../widgets/job_card.dart';
import 'service_order_screen.dart';
import 'settings_screen.dart';

class JobListScreen extends ConsumerStatefulWidget {
  final bool showAppBar;

  const JobListScreen({super.key, this.showAppBar = true});

  @override
  ConsumerState<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends ConsumerState<JobListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.index == 0) {
      ref.read(jobFilterProvider.notifier).state = JobFilter.today;
    } else {
      ref.read(jobFilterProvider.notifier).state = JobFilter.completed;
    }
  }

  void _onJobTap(Job job) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ServiceOrderScreen(job: job)),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.showAppBar ? _buildWithAppBar() : _buildWithoutAppBar();
  }

  Widget _buildWithAppBar() {
    return Scaffold(
      backgroundColor: AppColors.creamBg,
      appBar: AppBar(
        backgroundColor: AppColors.whiteBg,
        title: Text(
          'Work Orders',
          style: GoogleFonts.sourceSerif4(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          _buildSyncIndicator(),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
            color: AppColors.textPrimary,
          ),
        ],
        bottom: _buildTabBar(),
      ),
      body: _buildJobList(),
    );
  }

  Widget _buildWithoutAppBar() {
    return Column(
      children: [
        // Title section
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Work Orders',
                style: GoogleFonts.sourceSerif4(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              _buildSyncIndicator(),
            ],
          ),
        ),
        // Tab bar
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: AppColors.whiteBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              color: AppColors.primaryOrange,
              borderRadius: BorderRadius.circular(10),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: AppColors.textOnDark,
            unselectedLabelColor: AppColors.textSecondary,
            labelStyle: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            tabs: [
              _buildTab('Pending', ref.watch(pendingJobsCountProvider)),
              _buildTab('Completed', ref.watch(completedJobsCountProvider)),
            ],
            dividerColor: Colors.transparent,
            padding: const EdgeInsets.all(4),
          ),
        ),
        const SizedBox(height: 16),
        // Job list
        Expanded(child: _buildJobList()),
      ],
    );
  }

  Widget _buildTab(String label, int count) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (count > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.textOnDark.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  PreferredSizeWidget _buildTabBar() {
    final pendingCount = ref.watch(pendingJobsCountProvider);
    final completedCount = ref.watch(completedJobsCountProvider);

    return TabBar(
      controller: _tabController,
      labelColor: AppColors.primaryOrange,
      unselectedLabelColor: AppColors.textSecondary,
      indicatorColor: AppColors.primaryOrange,
      labelStyle: GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      tabs: [
        Tab(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Pending'),
              if (pendingCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$pendingCount',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: AppColors.textOnDark,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Tab(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Completed'),
              if (completedCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.successGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$completedCount',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: AppColors.textOnDark,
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

  Widget _buildSyncIndicator() {
    final pendingSync = ref.watch(pendingSyncJobsProvider);

    if (pendingSync.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.warningYellow.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sync, size: 16, color: AppColors.warningYellow),
            const SizedBox(width: 4),
            Text(
              '${pendingSync.length}',
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.warningYellow,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobList() {
    final jobsAsync = ref.watch(jobsProvider);
    final filter = ref.watch(jobFilterProvider);

    return jobsAsync.when(
      data: (jobs) {
        final filteredJobs = filter == JobFilter.today
            ? jobs.where((j) => !j.isCompleted).toList()
            : filter == JobFilter.completed
                ? jobs.where((j) => j.isCompleted).toList()
                : jobs;

        if (filteredJobs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  filter == JobFilter.today
                      ? Icons.check_circle_outline
                      : Icons.history,
                  size: 64,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 16),
                Text(
                  filter == JobFilter.today
                      ? 'All jobs completed!'
                      : 'No completed jobs yet',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(jobsProvider.notifier).loadJobs(),
          color: AppColors.primaryOrange,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            itemCount: filteredJobs.length,
            itemBuilder: (context, index) {
              final job = filteredJobs[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: JobCard(job: job, onTap: () => _onJobTap(job)),
              );
            },
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primaryOrange),
      ),
      error: (error, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.errorRed),
            const SizedBox(height: 16),
            Text(
              'Error loading jobs',
              style: GoogleFonts.outfit(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.read(jobsProvider.notifier).loadJobs(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
