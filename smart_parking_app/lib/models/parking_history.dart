class ParkingHistory {
  final String id;
  final String mallId;
  final String mallName;
  final DateTime entryTime;
  final DateTime? exitTime;
  final String zoneId;
  final String zoneName;
  final double duration;

  ParkingHistory({
    required this.id,
    required this.mallId,
    required this.mallName,
    required this.entryTime,
    this.exitTime,
    required this.zoneId,
    required this.zoneName,
    required this.duration,
  });

  bool get isActive => exitTime == null;

  factory ParkingHistory.fromJson(Map<String, dynamic> json) {
    return ParkingHistory(
      id: json['id'],
      mallId: json['mall_id'],
      mallName: json['mall_name'],
      entryTime: DateTime.parse(json['entry_time']),
      exitTime: json['exit_time'] != null ? DateTime.parse(json['exit_time']) : null,
      zoneId: json['zone_id'],
      zoneName: json['zone_name'],
      duration: json['duration'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mall_id': mallId,
      'mall_name': mallName,
      'entry_time': entryTime.toIso8601String(),
      'exit_time': exitTime?.toIso8601String(),
      'zone_id': zoneId,
      'zone_name': zoneName,
      'duration': duration,
    };
  }
}

