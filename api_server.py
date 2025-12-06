from flask import Flask, jsonify, request
from flask_cors import CORS
import sys
import os
from datetime import datetime

# Add ml directory to path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), 'ml'))
from predict import load_model_and_scaler, predict_single

app = Flask(__name__)
CORS(app)

# Load ML model
model, scaler = load_model_and_scaler('ml/custom_model_weights.json', 'ml/custom_scaler_params.json')

@app.route('/api/malls', methods=['GET'])
def get_malls():
    """Get all shopping malls"""
    malls = [
        {
            'id': '1',
            'name': 'Галерея',
            'address': 'Лиговский проспект, 30А',
            'image_url': 'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=400&h=300&fit=crop',
            'latitude': 59.9295,
            'longitude': 30.3607,
            'total_spots': 500,
            'overall_occupancy': 0.65,
            'zones': [
                {
                    'id': 'A',
                    'name': 'Зона A',
                    'occupancy_rate': 0.80,
                    'total_spots': 125,
                    'available_spots': 25
                },
                {
                    'id': 'B',
                    'name': 'Зона B',
                    'occupancy_rate': 0.65,
                    'total_spots': 125,
                    'available_spots': 44
                },
                {
                    'id': 'C',
                    'name': 'Зона C',
                    'occupancy_rate': 0.50,
                    'total_spots': 125,
                    'available_spots': 63
                },
                {
                    'id': 'D',
                    'name': 'Зона D',
                    'occupancy_rate': 0.40,
                    'total_spots': 125,
                    'available_spots': 75
                }
            ]
        },
        {
            'id': '2',
            'name': 'Мега Дыбенко',
            'address': 'Мурманское шоссе, 12, корп. 1',
            'image_url': 'https://images.unsplash.com/photo-1519567241046-7f570eee3ce6?w=400&h=300&fit=crop',
            'latitude': 59.9067,
            'longitude': 30.4837,
            'total_spots': 800,
            'overall_occupancy': 0.0,
            'coming_soon': True,
            'zones': []
        },
        {
            'id': '3',
            'name': 'Невский Центр',
            'address': 'Невский проспект, 114-116',
            'image_url': 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=400&h=300&fit=crop',
            'latitude': 59.9311,
            'longitude': 30.3609,
            'total_spots': 350,
            'overall_occupancy': 0.0,
            'coming_soon': True,
            'zones': []
        },
        {
            'id': '4',
            'name': 'Пулково',
            'address': 'Пулковское шоссе, 25, корп. 1',
            'image_url': 'https://images.unsplash.com/photo-1567359781514-3b964e2b04d6?w=400&h=300&fit=crop',
            'latitude': 59.8333,
            'longitude': 30.3167,
            'total_spots': 600,
            'overall_occupancy': 0.0,
            'coming_soon': True,
            'zones': []
        }
    ]
    return jsonify(malls)

@app.route('/api/malls/<mall_id>', methods=['GET'])
def get_mall(mall_id):
    """Get specific mall"""
    malls = get_malls().json
    mall = next((m for m in malls if m['id'] == mall_id), None)
    if mall:
        return jsonify(mall)
    return jsonify({'error': 'Mall not found'}), 404

@app.route('/api/predict', methods=['POST'])
def predict():
    """Predict parking occupancy using ML model"""
    data = request.json
    mall_id = data.get('mall_id')
    datetime_str = data.get('datetime')

    # Only support Галерея (mall_id=1) for now
    if mall_id != '1':
        return jsonify({
            'error': 'Coming soon',
            'message': 'Прогнозирование доступно только для ТЦ Галерея'
        }), 400

    # Parse datetime
    dt = datetime.fromisoformat(datetime_str.replace('Z', '+00:00'))

    # Prepare features for ML model
    hour = dt.hour
    day_of_week = dt.weekday()
    month = dt.month
    day_of_month = dt.day
    quarter = (month - 1) // 3 + 1
    is_weekend = 1 if day_of_week >= 5 else 0

    # Default values for other features
    vehicle_count = 1
    avg_traffic_level = 1.0 if (hour >= 10 and hour <= 20) else 0.5
    avg_weather_temp = 15
    weather_precipitation = 0
    avg_parking_duration = 2.5
    ev_percentage = 0.15

    # Zone percentages
    zone_a_pct = 0.3
    zone_b_pct = 0.3
    zone_c_pct = 0.2
    zone_d_pct = 0.2

    # Occupancy lags and moving averages
    base_occupancy = 0.5 if is_weekend else 0.4
    if hour >= 10 and hour <= 20:
        base_occupancy += 0.2

    occupancy_lag_1h = base_occupancy
    occupancy_lag_2h = base_occupancy - 0.05
    occupancy_lag_3h = base_occupancy - 0.08
    occupancy_lag_6h = base_occupancy - 0.1
    occupancy_lag_12h = base_occupancy - 0.15
    occupancy_lag_24h = base_occupancy - 0.2

    occupancy_ma_3h = base_occupancy - 0.05
    occupancy_ma_6h = base_occupancy - 0.08
    occupancy_ma_12h = base_occupancy - 0.12
    occupancy_ma_24h = base_occupancy - 0.15

    # Create feature array
    features = [
        hour, day_of_week, month, day_of_month, quarter, is_weekend,
        vehicle_count, avg_traffic_level, avg_weather_temp, weather_precipitation,
        avg_parking_duration, ev_percentage,
        zone_a_pct, zone_b_pct, zone_c_pct, zone_d_pct,
        occupancy_lag_1h, occupancy_lag_2h, occupancy_lag_3h,
        occupancy_lag_6h, occupancy_lag_12h, occupancy_lag_24h,
        occupancy_ma_3h, occupancy_ma_6h, occupancy_ma_12h, occupancy_ma_24h
    ]

    # Make prediction
    result = predict_single(features, model, scaler)

    # Add zone predictions
    zone_predictions = {
        'A': result['all_probabilities']['High'] * 0.9 + result['all_probabilities']['Medium'] * 0.5 + result['all_probabilities']['Low'] * 0.2,
        'B': result['all_probabilities']['High'] * 0.8 + result['all_probabilities']['Medium'] * 0.55 + result['all_probabilities']['Low'] * 0.25,
        'C': result['all_probabilities']['High'] * 0.7 + result['all_probabilities']['Medium'] * 0.5 + result['all_probabilities']['Low'] * 0.3,
        'D': result['all_probabilities']['High'] * 0.6 + result['all_probabilities']['Medium'] * 0.45 + result['all_probabilities']['Low'] * 0.35,
    }

    result['zone_predictions'] = zone_predictions
    result['predicted_for'] = datetime_str

    return jsonify(result)

@app.route('/api/malls/<mall_id>/realtime', methods=['GET'])
def get_realtime(mall_id):
    """Get real-time updates for a mall"""
    return get_mall(mall_id)

if __name__ == '__main__':
    print("Starting SmartParking API server...")
    print("ML model loaded successfully!")
    app.run(host='0.0.0.0', port=5000, debug=True)

