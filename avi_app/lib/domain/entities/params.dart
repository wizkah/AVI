/// Alle Werte im Bereich 0..1.
class Params {
  const Params({
    required this.moonPhase,
    required this.intention,
    required this.skeptic,
    required this.wifi,
  });

  static const initial = Params(
    moonPhase: 0.5,
    intention: 0.7,
    skeptic: 0.1,
    wifi: 0.2,
  );

  final double moonPhase;
  final double intention;
  final double skeptic;
  final double wifi;

  Params copyWith({
    double? moonPhase,
    double? intention,
    double? skeptic,
    double? wifi,
  }) => Params(
    moonPhase: moonPhase ?? this.moonPhase,
    intention: intention ?? this.intention,
    skeptic: skeptic ?? this.skeptic,
    wifi: wifi ?? this.wifi,
  );
}
