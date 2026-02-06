import 'package:flutter/foundation.dart';
import '../models/job.dart';

class StorageService {
  Future<void> saveCompletedJob(Job job) async {
    if (kIsWeb) {
      await _saveToLocalStorage(job);
    }
  }

  Future<Map<String, Job>> loadCompletedJobs() async {
    if (kIsWeb) {
      return _loadFromLocalStorage();
    }
    return {};
  }

  Future<void> _saveToLocalStorage(Job job) async {
    // Web localStorage implementation using dart:html would be here
    // For POC, we'll use in-memory storage that persists via state management
  }

  Future<Map<String, Job>> _loadFromLocalStorage() async {
    // Web localStorage implementation
    return {};
  }
}

// In-memory storage for the POC (simulates localStorage behavior)
class InMemoryStorageService {
  static final InMemoryStorageService _instance =
      InMemoryStorageService._internal();
  factory InMemoryStorageService() => _instance;
  InMemoryStorageService._internal();

  final Map<String, Job> _completedJobs = {};

  void saveCompletedJob(Job job) {
    _completedJobs[job.serviceOrderNumber] = job;
  }

  Map<String, Job> get completedJobs => Map.unmodifiable(_completedJobs);

  bool isJobCompleted(String serviceOrderNumber) {
    return _completedJobs.containsKey(serviceOrderNumber);
  }

  Job? getCompletedJob(String serviceOrderNumber) {
    return _completedJobs[serviceOrderNumber];
  }

  void clear() {
    _completedJobs.clear();
  }
}
