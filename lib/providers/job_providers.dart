import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/job.dart';
import '../data/mock_jobs.dart';
import '../services/hive_storage_service.dart';

enum JobFilter { today, completed, all }

class JobsNotifier extends StateNotifier<AsyncValue<List<Job>>> {
  JobsNotifier() : super(const AsyncValue.loading());

  Future<void> loadJobs() async {
    state = const AsyncValue.loading();
    try {
      final storedJobs = HiveStorageService.instance.getAllJobs();
      if (storedJobs.isEmpty) {
        final mockJobs = getMockJobs();
        await HiveStorageService.instance.saveJobs(mockJobs);
        state = AsyncValue.data(mockJobs);
      } else {
        state = AsyncValue.data(storedJobs);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateJob(Job updatedJob) async {
    state.whenData((jobs) async {
      final index = jobs.indexWhere(
        (job) => job.serviceOrderNumber == updatedJob.serviceOrderNumber,
      );
      if (index != -1) {
        final newJobs = List<Job>.from(jobs);
        newJobs[index] = updatedJob;
        await HiveStorageService.instance.saveJob(updatedJob);
        state = AsyncValue.data(newJobs);
      }
    });
  }

  Future<void> completeJob(Job job) async {
    final completedJob = job.copyWith(
      isCompleted: true,
      completedAt: DateTime.now(),
      pendingSync: true,
    );
    await updateJob(completedJob);
  }

  Future<void> addJob(Job job) async {
    state.whenData((jobs) async {
      final newJobs = List<Job>.from(jobs)..add(job);
      await HiveStorageService.instance.saveJob(job);
      state = AsyncValue.data(newJobs);
    });
  }

  Future<void> removeJob(String serviceOrderNumber) async {
    state.whenData((jobs) async {
      final newJobs = jobs.where((job) => job.serviceOrderNumber != serviceOrderNumber).toList();
      await HiveStorageService.instance.deleteJob(serviceOrderNumber);
      state = AsyncValue.data(newJobs);
    });
  }

  Future<void> markJobsSynced(List<String> serviceOrderNumbers) async {
    state.whenData((jobs) async {
      final newJobs = jobs.map((job) {
        if (serviceOrderNumbers.contains(job.serviceOrderNumber)) {
          return job.copyWith(pendingSync: false);
        }
        return job;
      }).toList();

      for (final soNumber in serviceOrderNumbers) {
        await HiveStorageService.instance.markJobSynced(soNumber);
      }
      state = AsyncValue.data(newJobs);
    });
  }

  Future<void> refreshFromStorage() async {
    final jobs = HiveStorageService.instance.getAllJobs();
    state = AsyncValue.data(jobs);
  }
}

// Main jobs provider
final jobsProvider = StateNotifierProvider<JobsNotifier, AsyncValue<List<Job>>>((ref) {
  final notifier = JobsNotifier();
  notifier.loadJobs();
  return notifier;
});

// Filter state provider
final jobFilterProvider = StateProvider<JobFilter>((ref) => JobFilter.today);

// Filtered jobs provider (computed)
final filteredJobsProvider = Provider<List<Job>>((ref) {
  final jobsAsync = ref.watch(jobsProvider);
  final filter = ref.watch(jobFilterProvider);

  return jobsAsync.when(
    data: (jobs) {
      switch (filter) {
        case JobFilter.today:
          return jobs.where((job) => !job.isCompleted).toList();
        case JobFilter.completed:
          return jobs.where((job) => job.isCompleted).toList();
        case JobFilter.all:
          return jobs;
      }
    },
    loading: () => [],
    error: (_, _) => [],
  );
});

// Active job (current work order in progress)
final activeJobProvider = Provider<Job?>((ref) {
  final jobsAsync = ref.watch(jobsProvider);
  return jobsAsync.when(
    data: (jobs) {
      try {
        return jobs.firstWhere((job) => !job.isCompleted);
      } catch (_) {
        return null;
      }
    },
    loading: () => null,
    error: (_, _) => null,
  );
});

// Selected job for detail view
final selectedJobProvider = StateProvider<Job?>((ref) => null);

// Pending jobs count
final pendingJobsCountProvider = Provider<int>((ref) {
  final jobsAsync = ref.watch(jobsProvider);
  return jobsAsync.when(
    data: (jobs) => jobs.where((job) => !job.isCompleted).length,
    loading: () => 0,
    error: (_, _) => 0,
  );
});

// Completed jobs count
final completedJobsCountProvider = Provider<int>((ref) {
  final jobsAsync = ref.watch(jobsProvider);
  return jobsAsync.when(
    data: (jobs) => jobs.where((job) => job.isCompleted).length,
    loading: () => 0,
    error: (_, _) => 0,
  );
});

// Jobs pending sync
final pendingSyncJobsProvider = Provider<List<Job>>((ref) {
  final jobsAsync = ref.watch(jobsProvider);
  return jobsAsync.when(
    data: (jobs) => jobs.where((job) => job.pendingSync).toList(),
    loading: () => [],
    error: (_, _) => [],
  );
});

// Get job by service order number
final jobByIdProvider = Provider.family<Job?, String>((ref, serviceOrderNumber) {
  final jobsAsync = ref.watch(jobsProvider);
  return jobsAsync.when(
    data: (jobs) {
      try {
        return jobs.firstWhere((job) => job.serviceOrderNumber == serviceOrderNumber);
      } catch (_) {
        return null;
      }
    },
    loading: () => null,
    error: (_, _) => null,
  );
});
