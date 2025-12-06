import 'parking_zone.dart';

class ShoppingMall {
  final String id;
  final String name;
  final String address;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final List<ParkingZone> zones;
  final int totalSpots;
  final double overallOccupancy;
  final bool comingSoon;

  ShoppingMall({
    required this.id,
    required this.name,
    required this.address,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.zones,
    required this.totalSpots,
    required this.overallOccupancy,
    this.comingSoon = false,
  });

  int get availableSpots {
    return zones.fold(0, (sum, zone) => sum + zone.availableSpots);
  }

  int get occupiedSpots => totalSpots - availableSpots;

  factory ShoppingMall.fromJson(Map<String, dynamic> json) {
    final zonesList = (json['zones'] as List?)
        ?.map((zone) => ParkingZone.fromJson(zone))
        .toList() ?? [];

    return ShoppingMall(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      imageUrl: json['image_url'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      zones: zonesList,
      totalSpots: json['total_spots'],
      overallOccupancy: json['overall_occupancy'].toDouble(),
      comingSoon: json['coming_soon'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'image_url': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'zones': zones.map((zone) => zone.toJson()).toList(),
      'total_spots': totalSpots,
      'overall_occupancy': overallOccupancy,
    };
  }
}

