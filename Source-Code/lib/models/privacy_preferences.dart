/// Immutable privacy & security settings stored locally on-device.
class PrivacyPreferences {
  const PrivacyPreferences({
    this.offlineOnlyMode = true,
    this.redactRecipientNotesInExports = true,
    this.confirmBeforeReset = true,
  });

  final bool offlineOnlyMode;
  final bool redactRecipientNotesInExports;
  final bool confirmBeforeReset;

  PrivacyPreferences copyWith({
    bool? offlineOnlyMode,
    bool? redactRecipientNotesInExports,
    bool? confirmBeforeReset,
  }) {
    return PrivacyPreferences(
      offlineOnlyMode: offlineOnlyMode ?? this.offlineOnlyMode,
      redactRecipientNotesInExports:
          redactRecipientNotesInExports ?? this.redactRecipientNotesInExports,
      confirmBeforeReset: confirmBeforeReset ?? this.confirmBeforeReset,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'offlineOnlyMode': offlineOnlyMode,
        'redactRecipientNotesInExports': redactRecipientNotesInExports,
        'confirmBeforeReset': confirmBeforeReset,
      };

  factory PrivacyPreferences.fromJson(Map<String, dynamic> json) {
    return PrivacyPreferences(
      offlineOnlyMode: json['offlineOnlyMode'] != false,
      redactRecipientNotesInExports:
          json['redactRecipientNotesInExports'] != false,
      confirmBeforeReset: json['confirmBeforeReset'] != false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PrivacyPreferences &&
        other.offlineOnlyMode == offlineOnlyMode &&
        other.redactRecipientNotesInExports == redactRecipientNotesInExports &&
        other.confirmBeforeReset == confirmBeforeReset;
  }

  @override
  int get hashCode => Object.hash(
        offlineOnlyMode,
        redactRecipientNotesInExports,
        confirmBeforeReset,
      );
}
