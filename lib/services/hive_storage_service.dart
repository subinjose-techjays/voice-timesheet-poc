import 'package:hive_flutter/hive_flutter.dart';
import '../models/job.dart';
import '../models/parsed_timesheet.dart';
import '../models/material_item.dart';
import '../models/receipt.dart';
import '../models/work_item.dart';
import '../models/vendor.dart';
import '../models/customer_contact.dart';
import '../models/property_details.dart';
import '../models/invoice.dart';

class HiveStorageService {
  static const String _jobsBoxName = 'jobs';
  static const String _settingsBoxName = 'settings';

  static HiveStorageService? _instance;
  static HiveStorageService get instance {
    _instance ??= HiveStorageService._();
    return _instance!;
  }

  HiveStorageService._();

  late Box<Job> _jobsBox;
  late Box<dynamic> _settingsBox;

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MaterialItemAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ReceiptAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ParsedTimesheetAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(JobAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(WorkItemAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(VendorAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(CustomerContactAdapter());
    }
    if (!Hive.isAdapterRegistered(7)) {
      Hive.registerAdapter(PropertyDetailsAdapter());
    }
    if (!Hive.isAdapterRegistered(9)) {
      Hive.registerAdapter(InvoiceAdapter());
    }

    // Open boxes
    _jobsBox = await Hive.openBox<Job>(_jobsBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);

    _initialized = true;
  }

  // Jobs operations
  Future<void> saveJob(Job job) async {
    await _jobsBox.put(job.serviceOrderNumber, job);
  }

  Future<void> saveJobs(List<Job> jobs) async {
    final Map<String, Job> jobsMap = {
      for (var job in jobs) job.serviceOrderNumber: job
    };
    await _jobsBox.putAll(jobsMap);
  }

  Job? getJob(String serviceOrderNumber) {
    return _jobsBox.get(serviceOrderNumber);
  }

  List<Job> getAllJobs() {
    return _jobsBox.values.toList();
  }

  List<Job> getPendingJobs() {
    return _jobsBox.values.where((job) => !job.isCompleted).toList();
  }

  List<Job> getCompletedJobs() {
    return _jobsBox.values.where((job) => job.isCompleted).toList();
  }

  List<Job> getJobsPendingSync() {
    return _jobsBox.values.where((job) => job.pendingSync).toList();
  }

  Future<void> markJobSynced(String serviceOrderNumber) async {
    final job = _jobsBox.get(serviceOrderNumber);
    if (job != null) {
      job.pendingSync = false;
      await job.save();
    }
  }

  Future<void> deleteJob(String serviceOrderNumber) async {
    await _jobsBox.delete(serviceOrderNumber);
  }

  Future<void> clearAllJobs() async {
    await _jobsBox.clear();
  }

  // Settings operations
  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  T? getSetting<T>(String key, {T? defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue) as T?;
  }

  bool getOfflineMode() {
    return getSetting<bool>('offline_mode', defaultValue: false) ?? false;
  }

  Future<void> setOfflineMode(bool enabled) async {
    await saveSetting('offline_mode', enabled);
  }

  // Listen to changes
  Stream<BoxEvent> watchJobs() {
    return _jobsBox.watch();
  }

  Stream<BoxEvent> watchSettings() {
    return _settingsBox.watch();
  }
}
