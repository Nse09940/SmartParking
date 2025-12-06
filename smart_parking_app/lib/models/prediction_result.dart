class PredictionResult {
  final String className;
  final int classCode;
  final double confidence;
  final Map<String, double> allProbabilities;
  final DateTime predictedFor;
  final Map<String, double> zonePredictions;

  PredictionResult({
    required this.className,
    required this.classCode,
    required this.confidence,
    required this.allProbabilities,
    required this.predictedFor,
    required this.zonePredictions,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      className: json['class'],
      classCode: json['class_code'],
      confidence: json['confidence'].toDouble(),
      allProbabilities: Map<String, double>.from(json['all_probabilities']),
      predictedFor: DateTime.parse(json['predicted_for']),
      zonePredictions: Map<String, double>.from(json['zone_predictions'] ?? {}),
    );
  }

  double get estimatedOccupancy {
    final low = allProbabilities['Low'] ?? 0.0;
    final medium = allProbabilities['Medium'] ?? 0.0;
    final high = allProbabilities['High'] ?? 0.0;
    
    return low * 0.15 + medium * 0.50 + high * 0.85;
  }

  Map<String, dynamic> toJson() {
    return {
      'class': className,
      'class_code': classCode,
      'confidence': confidence,
      'all_probabilities': allProbabilities,
      'predicted_for': predictedFor.toIso8601String(),
      'zone_predictions': zonePredictions,
    };
  }
}

