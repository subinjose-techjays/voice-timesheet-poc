import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/hive_storage_service.dart';

// Offline mode provider
final offlineModeProvider = StateNotifierProvider<OfflineModeNotifier, bool>((ref) {
  return OfflineModeNotifier();
});

class OfflineModeNotifier extends StateNotifier<bool> {
  OfflineModeNotifier() : super(false) {
    _loadFromStorage();
  }

  void _loadFromStorage() {
    state = HiveStorageService.instance.getOfflineMode();
  }

  Future<void> setOfflineMode(bool enabled) async {
    state = enabled;
    await HiveStorageService.instance.setOfflineMode(enabled);
  }

  Future<void> toggle() async {
    await setOfflineMode(!state);
  }
}
