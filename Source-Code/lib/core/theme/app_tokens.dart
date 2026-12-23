import 'package:flutter/material.dart';

class AppTokens {
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space88 = 88;
  static const double space96 = 96;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  static const EdgeInsets pagePadding = EdgeInsets.all(space16);
  static const EdgeInsets cardPadding = EdgeInsets.all(space16);
}

class ReadinessColors extends ThemeExtension<ReadinessColors> {
  final Color critical;
  final Color onCritical;
  final Color criticalContainer;
  final Color high;
  final Color onHigh;
  final Color highContainer;
  final Color moderate;
  final Color onModerate;
  final Color moderateContainer;
  final Color ready;
  final Color onReady;
  final Color readyContainer;

  const ReadinessColors({
    required this.critical,
    required this.onCritical,
    required this.criticalContainer,
    required this.high,
    required this.onHigh,
    required this.highContainer,
    required this.moderate,
    required this.onModerate,
    required this.moderateContainer,
    required this.ready,
    required this.onReady,
    required this.readyContainer,
  });

  static const light = ReadinessColors(
    critical: Color(0xFFBA1A1A),
    onCritical: Color(0xFFFFFFFF),
    criticalContainer: Color(0xFFFFDAD6),
    high: Color(0xFFC25E00),
    onHigh: Color(0xFFFFFFFF),
    highContainer: Color(0xFFFFDCC3),
    moderate: Color(0xFF8A6A00),
    onModerate: Color(0xFFFFFFFF),
    moderateContainer: Color(0xFFFFE08A),
    ready: Color(0xFF1F7A4A),
    onReady: Color(0xFFFFFFFF),
    readyContainer: Color(0xFFB8F2CC),
  );

  static const dark = ReadinessColors(
    critical: Color(0xFFFFB4AB),
    onCritical: Color(0xFF690005),
    criticalContainer: Color(0xFF93000A),
    high: Color(0xFFFFB77F),
    onHigh: Color(0xFF4E2600),
    highContainer: Color(0xFF6F3900),
    moderate: Color(0xFFE5C44A),
    onModerate: Color(0xFF3D2E00),
    moderateContainer: Color(0xFF584400),
    ready: Color(0xFF7DDAA2),
    onReady: Color(0xFF00391F),
    readyContainer: Color(0xFF00522F),
  );

  @override
  ReadinessColors copyWith({
    Color? critical,
    Color? onCritical,
    Color? criticalContainer,
    Color? high,
    Color? onHigh,
    Color? highContainer,
    Color? moderate,
    Color? onModerate,
    Color? moderateContainer,
    Color? ready,
    Color? onReady,
    Color? readyContainer,
  }) {
    return ReadinessColors(
      critical: critical ?? this.critical,
      onCritical: onCritical ?? this.onCritical,
      criticalContainer: criticalContainer ?? this.criticalContainer,
      high: high ?? this.high,
      onHigh: onHigh ?? this.onHigh,
      highContainer: highContainer ?? this.highContainer,
      moderate: moderate ?? this.moderate,
      onModerate: onModerate ?? this.onModerate,
      moderateContainer: moderateContainer ?? this.moderateContainer,
      ready: ready ?? this.ready,
      onReady: onReady ?? this.onReady,
      readyContainer: readyContainer ?? this.readyContainer,
    );
  }

  @override
  ThemeExtension<ReadinessColors> lerp(
    covariant ThemeExtension<ReadinessColors>? other,
    double t,
  ) {
    if (other is! ReadinessColors) return this;
    return ReadinessColors(
      critical: Color.lerp(critical, other.critical, t)!,
      onCritical: Color.lerp(onCritical, other.onCritical, t)!,
      criticalContainer:
          Color.lerp(criticalContainer, other.criticalContainer, t)!,
      high: Color.lerp(high, other.high, t)!,
      onHigh: Color.lerp(onHigh, other.onHigh, t)!,
      highContainer: Color.lerp(highContainer, other.highContainer, t)!,
      moderate: Color.lerp(moderate, other.moderate, t)!,
      onModerate: Color.lerp(onModerate, other.onModerate, t)!,
      moderateContainer:
          Color.lerp(moderateContainer, other.moderateContainer, t)!,
      ready: Color.lerp(ready, other.ready, t)!,
      onReady: Color.lerp(onReady, other.onReady, t)!,
      readyContainer: Color.lerp(readyContainer, other.readyContainer, t)!,
    );
  }
}
