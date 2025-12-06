import 'package:flutter/material.dart';

enum OccupancyLevel {
  low,
  medium,
  high,
}

class ParkingZone {
  final String id;
  final String name;
  final double occupancyRate;
  final int totalSpots;
  final int availableSpots;
  final Color color;

  ParkingZone({
    required this.id,
    required this.name,
    required this.occupancyRate,
    required this.totalSpots,
    required this.availableSpots,
    required this.color,
  });

  OccupancyLevel get occupancyLevel {
    if (occupancyRate < 0.33) return OccupancyLevel.low;
    if (occupancyRate < 0.66) return OccupancyLevel.medium;
    return OccupancyLevel.high;
  }

  int get occupiedSpots => totalSpots - availableSpots;

  factory ParkingZone.fromJson(Map<String, dynamic> json) {
    return ParkingZone(
      id: json['id'],
      name: json['name'],
      occupancyRate: json['occupancy_rate'].toDouble(),
      totalSpots: json['total_spots'],
      availableSpots: json['available_spots'],
      color: _colorFromOccupancy(json['occupancy_rate'].toDouble()),
    );
  }

  static Color _colorFromOccupancy(double rate) {
    if (rate < 0.5) return Colors.green;
    if (rate < 0.75) return Colors.orange;
    return Colors.red;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'occupancy_rate': occupancyRate,
      'total_spots': totalSpots,
      'available_spots': availableSpots,
    };
  }
}

