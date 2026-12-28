/// Offline log entry recording a responsible supply handoff.
class ShareLogEntry {
  const ShareLogEntry({
    required this.id,
    required this.supplyName,
    required this.quantityShared,
    required this.unit,
    required this.recipientNote,
    required this.timestamp,
  });

  final String id;
  final String supplyName;
  final int quantityShared;
  final String unit;
  final String recipientNote;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'supplyName': supplyName,
        'quantityShared': quantityShared,
        'unit': unit,
        'recipientNote': recipientNote,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ShareLogEntry.fromJson(Map<String, dynamic> json) {
    return ShareLogEntry(
      id: (json['id'] ?? '').toString(),
      supplyName: (json['supplyName'] ?? '').toString(),
      quantityShared: (json['quantityShared'] as num?)?.toInt() ?? 0,
      unit: (json['unit'] ?? 'units').toString(),
      recipientNote: (json['recipientNote'] ?? '').toString(),
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
