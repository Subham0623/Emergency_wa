class WatchZone {
  final String name;
  final String address;
  final int radiusKm;
  final bool alertsEnabled;
  final int warningCount;

  const WatchZone({
    required this.name,
    required this.address,
    this.radiusKm = 1,
    this.alertsEnabled = true,
    this.warningCount = 0,
  });

  WatchZone copyWith({int? radiusKm, bool? alertsEnabled}) {
    return WatchZone(
      name: name,
      address: address,
      radiusKm: radiusKm ?? this.radiusKm,
      alertsEnabled: alertsEnabled ?? this.alertsEnabled,
      warningCount: warningCount,
    );
  }
}
