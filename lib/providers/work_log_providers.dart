import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/material_item.dart';
import '../models/receipt.dart';

// Recording state enum
enum RecordingState {
  idle,
  recording,
  processing,
  completed,
  error,
}

// Work log form state
class WorkLogState {
  final String technicianName;
  final DateTime date;
  final String workOrderNumber;
  final String status;
  final String address;
  final String jobType;
  final DateTime? timeIn;
  final DateTime? lunchStart;
  final DateTime? lunchEnd;
  final DateTime? timeOut;
  final double? totalManhours;
  final List<WorkItemEntry> workItems;
  final String? vendorName;
  final String? receiptNumber;
  final bool keysOut;
  final bool keysIn;
  final bool hoa;
  final String? signature;
  final bool isSubmitting;
  final String? errorMessage;

  WorkLogState({
    this.technicianName = '',
    DateTime? date,
    this.workOrderNumber = '',
    this.status = 'In Progress',
    this.address = '',
    this.jobType = 'Routine',
    this.timeIn,
    this.lunchStart,
    this.lunchEnd,
    this.timeOut,
    this.totalManhours,
    List<WorkItemEntry>? workItems,
    this.vendorName,
    this.receiptNumber,
    this.keysOut = false,
    this.keysIn = false,
    this.hoa = false,
    this.signature,
    this.isSubmitting = false,
    this.errorMessage,
  })  : date = date ?? DateTime.now(),
        workItems = workItems ?? [];

  WorkLogState copyWith({
    String? technicianName,
    DateTime? date,
    String? workOrderNumber,
    String? status,
    String? address,
    String? jobType,
    DateTime? timeIn,
    DateTime? lunchStart,
    DateTime? lunchEnd,
    DateTime? timeOut,
    double? totalManhours,
    List<WorkItemEntry>? workItems,
    String? vendorName,
    String? receiptNumber,
    bool? keysOut,
    bool? keysIn,
    bool? hoa,
    String? signature,
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return WorkLogState(
      technicianName: technicianName ?? this.technicianName,
      date: date ?? this.date,
      workOrderNumber: workOrderNumber ?? this.workOrderNumber,
      status: status ?? this.status,
      address: address ?? this.address,
      jobType: jobType ?? this.jobType,
      timeIn: timeIn ?? this.timeIn,
      lunchStart: lunchStart ?? this.lunchStart,
      lunchEnd: lunchEnd ?? this.lunchEnd,
      timeOut: timeOut ?? this.timeOut,
      totalManhours: totalManhours ?? this.totalManhours,
      workItems: workItems ?? this.workItems,
      vendorName: vendorName ?? this.vendorName,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      keysOut: keysOut ?? this.keysOut,
      keysIn: keysIn ?? this.keysIn,
      hoa: hoa ?? this.hoa,
      signature: signature ?? this.signature,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Work item entry
class WorkItemEntry {
  final String id;
  final String description;
  final double? hours;
  final bool hasMaterial;

  const WorkItemEntry({
    required this.id,
    required this.description,
    this.hours,
    this.hasMaterial = false,
  });

  WorkItemEntry copyWith({
    String? id,
    String? description,
    double? hours,
    bool? hasMaterial,
  }) {
    return WorkItemEntry(
      id: id ?? this.id,
      description: description ?? this.description,
      hours: hours ?? this.hours,
      hasMaterial: hasMaterial ?? this.hasMaterial,
    );
  }
}

// Work log notifier
class WorkLogNotifier extends StateNotifier<WorkLogState> {
  WorkLogNotifier() : super(WorkLogState());

  void updateTechnicianName(String name) {
    state = state.copyWith(technicianName: name);
  }

  void updateDate(DateTime date) {
    state = state.copyWith(date: date);
  }

  void updateWorkOrderNumber(String number) {
    state = state.copyWith(workOrderNumber: number);
  }

  void updateStatus(String status) {
    state = state.copyWith(status: status);
  }

  void updateAddress(String address) {
    state = state.copyWith(address: address);
  }

  void updateJobType(String jobType) {
    state = state.copyWith(jobType: jobType);
  }

  void updateTimeIn(DateTime? time) {
    state = state.copyWith(timeIn: time);
    _calculateManhours();
  }

  void updateLunchStart(DateTime? time) {
    state = state.copyWith(lunchStart: time);
    _calculateManhours();
  }

  void updateLunchEnd(DateTime? time) {
    state = state.copyWith(lunchEnd: time);
    _calculateManhours();
  }

  void updateTimeOut(DateTime? time) {
    state = state.copyWith(timeOut: time);
    _calculateManhours();
  }

  void _calculateManhours() {
    if (state.timeIn != null && state.timeOut != null) {
      double totalMinutes = state.timeOut!.difference(state.timeIn!).inMinutes.toDouble();

      // Subtract lunch break if both start and end are set
      if (state.lunchStart != null && state.lunchEnd != null) {
        totalMinutes -= state.lunchEnd!.difference(state.lunchStart!).inMinutes.toDouble();
      }

      state = state.copyWith(totalManhours: totalMinutes / 60);
    }
  }

  void addWorkItem(WorkItemEntry item) {
    state = state.copyWith(workItems: [...state.workItems, item]);
  }

  void updateWorkItem(int index, WorkItemEntry item) {
    final newItems = List<WorkItemEntry>.from(state.workItems);
    if (index >= 0 && index < newItems.length) {
      newItems[index] = item;
      state = state.copyWith(workItems: newItems);
    }
  }

  void removeWorkItem(int index) {
    final newItems = List<WorkItemEntry>.from(state.workItems);
    if (index >= 0 && index < newItems.length) {
      newItems.removeAt(index);
      state = state.copyWith(workItems: newItems);
    }
  }

  void updateVendorName(String? vendor) {
    state = state.copyWith(vendorName: vendor);
  }

  void updateReceiptNumber(String? number) {
    state = state.copyWith(receiptNumber: number);
  }

  void updateKeysOut(bool value) {
    state = state.copyWith(keysOut: value);
  }

  void updateKeysIn(bool value) {
    state = state.copyWith(keysIn: value);
  }

  void updateHoa(bool value) {
    state = state.copyWith(hoa: value);
  }

  void updateSignature(String? signature) {
    state = state.copyWith(signature: signature);
  }

  void setSubmitting(bool isSubmitting) {
    state = state.copyWith(isSubmitting: isSubmitting);
  }

  void setError(String? error) {
    state = state.copyWith(errorMessage: error, isSubmitting: false);
  }

  void reset() {
    state = WorkLogState();
  }

  void initFromJob({
    required String workOrderNumber,
    required String address,
    String? technicianName,
  }) {
    state = WorkLogState(
      workOrderNumber: workOrderNumber,
      address: address,
      technicianName: technicianName ?? '',
      date: DateTime.now(),
    );
  }
}

// Providers
final workLogProvider = StateNotifierProvider<WorkLogNotifier, WorkLogState>((ref) {
  return WorkLogNotifier();
});

// Recording state provider
final recordingStateProvider = StateProvider<RecordingState>((ref) => RecordingState.idle);

// Materials list provider
class MaterialsNotifier extends StateNotifier<List<MaterialItem>> {
  MaterialsNotifier() : super([]);

  void addMaterial(MaterialItem item) {
    state = [...state, item];
  }

  void updateMaterial(int index, MaterialItem item) {
    final newList = List<MaterialItem>.from(state);
    if (index >= 0 && index < newList.length) {
      newList[index] = item;
      state = newList;
    }
  }

  void removeMaterial(int index) {
    if (index >= 0 && index < state.length) {
      final newList = List<MaterialItem>.from(state);
      newList.removeAt(index);
      state = newList;
    }
  }

  void setMaterials(List<MaterialItem> materials) {
    state = materials;
  }

  void clear() {
    state = [];
  }

  double get totalCost {
    return state.fold(0, (sum, item) => sum + (item.cost ?? 0));
  }
}

final materialsProvider = StateNotifierProvider<MaterialsNotifier, List<MaterialItem>>((ref) {
  return MaterialsNotifier();
});

// Receipts list provider
class ReceiptsNotifier extends StateNotifier<List<Receipt>> {
  ReceiptsNotifier() : super([]);

  void addReceipt(Receipt receipt) {
    state = [...state, receipt];
  }

  void updateReceipt(int index, Receipt receipt) {
    final newList = List<Receipt>.from(state);
    if (index >= 0 && index < newList.length) {
      newList[index] = receipt;
      state = newList;
    }
  }

  void removeReceipt(int index) {
    if (index >= 0 && index < state.length) {
      final newList = List<Receipt>.from(state);
      newList.removeAt(index);
      state = newList;
    }
  }

  void setReceipts(List<Receipt> receipts) {
    state = receipts;
  }

  void clear() {
    state = [];
  }

  double get totalAmount {
    return state.fold(0, (sum, item) => sum + (item.amount ?? 0));
  }
}

final receiptsProvider = StateNotifierProvider<ReceiptsNotifier, List<Receipt>>((ref) {
  return ReceiptsNotifier();
});

// Total materials cost (computed)
final totalMaterialsCostProvider = Provider<double>((ref) {
  final materials = ref.watch(materialsProvider);
  return materials.fold(0, (sum, item) => sum + (item.cost ?? 0));
});

// Total receipts amount (computed)
final totalReceiptsAmountProvider = Provider<double>((ref) {
  final receipts = ref.watch(receiptsProvider);
  return receipts.fold(0, (sum, item) => sum + (item.amount ?? 0));
});
