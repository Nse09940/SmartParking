import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/shopping_mall.dart';
import '../models/prediction_result.dart';
import '../models/parking_zone.dart';

class ApiService {
  // Update this to your backend URL
  static const String baseUrl = 'http://localhost:5000/api';

  // Helper function to get color from occupancy rate
  static Color _getColorFromOccupancy(double rate) {
    if (rate < 0.5) return Colors.green;
    if (rate < 0.75) return Colors.orange;
    return Colors.red;
  }

  // Get all shopping malls
  Future<List<ShoppingMall>> getShoppingMalls() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/malls'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((mall) => ShoppingMall.fromJson(mall)).toList();
      } else {
        throw Exception('Failed to load shopping malls');
      }
    } catch (e) {
      // Return mock data if API is not available
      return _getMockMalls();
    }
  }

  // Get specific mall by ID
  Future<ShoppingMall> getMallById(String mallId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/malls/$mallId'));

      if (response.statusCode == 200) {
        return ShoppingMall.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load mall');
      }
    } catch (e) {
      // Return mock data if API is not available
      return _getMockMalls().firstWhere((mall) => mall.id == mallId);
    }
  }

  // Predict parking occupancy
  Future<PredictionResult> predictOccupancy({
    required String mallId,
    required DateTime dateTime,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/predict'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'mall_id': mallId,
          'datetime': dateTime.toIso8601String(),
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return PredictionResult.fromJson(json.decode(response.body));
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to predict occupancy');
      }
    } catch (e) {
      print('Prediction Error: $e');
      // Return mock prediction if API is not available
      return _getMockPrediction(dateTime);
    }
  }

  // Get real-time updates for a mall
  Future<ShoppingMall> getRealTimeUpdate(String mallId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/malls/$mallId/realtime'));

      if (response.statusCode == 200) {
        return ShoppingMall.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to get real-time update');
      }
    } catch (e) {
      return getMallById(mallId);
    }
  }

  // Mock data for development
  List<ShoppingMall> _getMockMalls() {
    return [
      ShoppingMall(
        id: '1',
        name: 'Галерея',
        address: 'Лиговский проспект, 30А',
        imageUrl: 'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=400&h=300&fit=crop',
        latitude: 59.9295,
        longitude: 30.3607,
        totalSpots: 500,
        overallOccupancy: 0.65,
        comingSoon: false,
        zones: [
          ParkingZone(
            id: 'A',
            name: 'Зона A',
            occupancyRate: 0.80,
            totalSpots: 125,
            availableSpots: 25,
            color: _getColorFromOccupancy(0.80),
          ),
          ParkingZone(
            id: 'B',
            name: 'Зона B',
            occupancyRate: 0.65,
            totalSpots: 125,
            availableSpots: 44,
            color: _getColorFromOccupancy(0.65),
          ),
          ParkingZone(
            id: 'C',
            name: 'Зона C',
            occupancyRate: 0.50,
            totalSpots: 125,
            availableSpots: 63,
            color: _getColorFromOccupancy(0.50),
          ),
          ParkingZone(
            id: 'D',
            name: 'Зона D',
            occupancyRate: 0.40,
            totalSpots: 125,
            availableSpots: 75,
            color: _getColorFromOccupancy(0.40),
          ),
        ],
      ),
      ShoppingMall(
        id: '2',
        name: 'Мега Дыбенко',
        address: 'Мурманское шоссе, 12, корп. 1',
        imageUrl: 'https://images.unsplash.com/photo-1519567241046-7f570eee3ce6?w=400&h=300&fit=crop',
        latitude: 59.9067,
        longitude: 30.4837,
        totalSpots: 800,
        overallOccupancy: 0.0,
        comingSoon: true,
        zones: [],
      ),
      ShoppingMall(
        id: '3',
        name: 'Невский Центр',
        address: 'Невский проспект, 114-116',
        imageUrl: 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=400&h=300&fit=crop',
        latitude: 59.9311,
        longitude: 30.3609,
        totalSpots: 350,
        overallOccupancy: 0.0,
        comingSoon: true,
        zones: [],
      ),
      ShoppingMall(
        id: '4',
        name: 'Пулково',
        address: 'Пулковское шоссе, 25, корп. 1',
        imageUrl: 'https://images.unsplash.com/photo-1567359781514-3b964e2b04d6?w=400&h=300&fit=crop',
        latitude: 59.8333,
        longitude: 30.3167,
        totalSpots: 600,
        overallOccupancy: 0.0,
        comingSoon: true,
        zones: [],
      ),
    ];
  }

  PredictionResult _getMockPrediction(DateTime dateTime) {
    final hour = dateTime.hour;
    final isWeekend = dateTime.weekday >= 6;

    // Simple heuristic for mock prediction
    double lowProb = 0.2;
    double mediumProb = 0.5;
    double highProb = 0.3;

    if (hour >= 10 && hour <= 20) {
      if (isWeekend) {
        lowProb = 0.1;
        mediumProb = 0.3;
        highProb = 0.6;
      } else {
        lowProb = 0.15;
        mediumProb = 0.45;
        highProb = 0.4;
      }
    } else {
      lowProb = 0.6;
      mediumProb = 0.3;
      highProb = 0.1;
    }

    String className = 'Medium';
    int classCode = 1;
    double confidence = mediumProb;

    if (highProb > mediumProb && highProb > lowProb) {
      className = 'High';
      classCode = 2;
      confidence = highProb;
    } else if (lowProb > mediumProb && lowProb > highProb) {
      className = 'Low';
      classCode = 0;
      confidence = lowProb;
    }

    return PredictionResult(
      className: className,
      classCode: classCode,
      confidence: confidence,
      allProbabilities: {
        'Low': lowProb,
        'Medium': mediumProb,
        'High': highProb,
      },
      predictedFor: dateTime,
      zonePredictions: {
        'A': highProb * 0.9 + mediumProb * 0.5 + lowProb * 0.2,
        'B': highProb * 0.8 + mediumProb * 0.55 + lowProb * 0.25,
        'C': highProb * 0.7 + mediumProb * 0.5 + lowProb * 0.3,
        'D': highProb * 0.6 + mediumProb * 0.45 + lowProb * 0.35,
      },
    );
  }
}

