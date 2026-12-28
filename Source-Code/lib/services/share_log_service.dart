import '../data/storage/local_storage.dart';
import '../models/share_log_entry.dart';
import '../models/supply_item.dart';

/// Tracks responsible supply handoffs and builds shareable text summaries.
class ShareLogService {
  ShareLogService({
    LocalStorage? storage,
    this.storageKey = 'share_logs_v1',
  }) : _storage = storage ?? InMemoryLocalStorage();

  final LocalStorage _storage;
  final String storageKey;
  final List<ShareLogEntry> _entries = <ShareLogEntry>[];

  List<ShareLogEntry> get entries => List<ShareLogEntry>.unmodifiable(_entries);

  int get totalUnitsShared =>
      _entries.fold(0, (sum, entry) => sum + entry.quantityShared);

  Future<void> load() async {
    final data = await _storage.readJson(storageKey);
    if (data == null) return;
    final rawList = data['entries'];
    if (rawList is! List) return;
    _entries
      ..clear()
      ..addAll(
        rawList
            .whereType<Map<String, dynamic>>()
            .map(ShareLogEntry.fromJson)
            .where((entry) => entry.id.isNotEmpty),
      );
  }

  Future<ShareLogEntry> recordShare({
    required String supplyName,
    required int quantityShared,
    required String unit,
    String recipientNote = '',
    DateTime? timestamp,
  }) async {
    if (supplyName.trim().isEmpty) {
      throw ArgumentError.value(supplyName, 'supplyName', 'Must not be empty.');
    }
    if (quantityShared <= 0) {
      throw ArgumentError.value(
        quantityShared,
        'quantityShared',
        'Must be > 0.',
      );
    }
    final when = timestamp ?? DateTime.now();
    final entry = ShareLogEntry(
      id: 'shr-${when.microsecondsSinceEpoch}',
      supplyName: supplyName.trim(),
      quantityShared: quantityShared,
      unit: unit.trim().isEmpty ? 'units' : unit.trim(),
      recipientNote: recipientNote.trim(),
      timestamp: when,
    );
    _entries.insert(0, entry);
    await _storage.writeJson(storageKey, <String, dynamic>{
      'entries': _entries.map((e) => e.toJson()).toList(growable: false),
    });
    return entry;
  }

  static String formatAvailableSummary(List<SupplyItem> supplies) {
    final available = supplies.where((item) => item.isAvailable).toList();
    if (available.isEmpty) {
      return 'SupplyShare: No available supplies listed right now.';
    }
    final buffer = StringBuffer('SupplyShare Available Supplies:\n');
    for (final item in available) {
      buffer.writeln(
        '- ${item.name}: ${item.quantity} ${item.unit} (${item.category}, ${item.condition})',
      );
    }
    return buffer.toString().trimRight();
  }
}
