import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/shopping_mall.dart';
import '../theme/app_theme.dart';
import 'parking_map_screen.dart';
import 'prediction_screen.dart';

class MallDetailsScreen extends StatefulWidget {
  final ShoppingMall mall;

  const MallDetailsScreen({super.key, required this.mall});

  @override
  State<MallDetailsScreen> createState() => _MallDetailsScreenState();
}

class _MallDetailsScreenState extends State<MallDetailsScreen> {
  final ApiService _apiService = ApiService();
  late ShoppingMall _mall;
  DateTime _lastUpdate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _mall = widget.mall;
    _refreshData();
  }

  Future<void> _refreshData() async {
    try {
      final updatedMall = await _apiService.getRealTimeUpdate(_mall.id);
      setState(() {
        _mall = updatedMall;
        _lastUpdate = DateTime.now();
      });
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero Image AppBar
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _mall.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 3.0,
                      color: Color.fromARGB(255, 0, 0, 0),
                    ),
                  ],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _mall.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.store, size: 100),
                      );
                    },
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                onPressed: _refreshData,
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLastUpdateInfo(),
                  const SizedBox(height: 20),
                  _buildOccupancyOverview(),
                  const SizedBox(height: 20),
                  _buildZonesGrid(),
                  const SizedBox(height: 20),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastUpdateInfo() {
    final timeFormat = DateFormat('HH:mm:ss');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            'Обновлено: ${timeFormat.format(_lastUpdate)}',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildOccupancyOverview() {
    final occupancyColor = _mall.overallOccupancy < 0.5
        ? AppTheme.availableColor
        : _mall.overallOccupancy < 0.75
            ? AppTheme.moderateColor
            : AppTheme.fullColor;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Общая загруженность',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: occupancyColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(_mall.overallOccupancy * 100).toInt()}%',
                    style: TextStyle(
                      color: occupancyColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _mall.overallOccupancy,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(occupancyColor),
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildOverviewStat(
                    label: 'Всего мест',
                    value: _mall.totalSpots.toString(),
                    icon: Icons.local_parking_rounded,
                    color: AppTheme.primaryColor,
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.grey[300],
                ),
                Expanded(
                  child: _buildOverviewStat(
                    label: 'Занято',
                    value: _mall.occupiedSpots.toString(),
                    icon: Icons.cancel_rounded,
                    color: AppTheme.fullColor,
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.grey[300],
                ),
                Expanded(
                  child: _buildOverviewStat(
                    label: 'Свободно',
                    value: _mall.availableSpots.toString(),
                    icon: Icons.check_circle_rounded,
                    color: AppTheme.availableColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewStat({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildZonesGrid() {
    final zones = _mall.zones;

    if (zones.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Text(
              'Информация о зонах скоро появится',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Парковочные зоны',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.4, // Increased from 1.3 to prevent overflow
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: zones.length,
          itemBuilder: (context, index) {
            final zone = zones[index];
            final occupancyPercent = ((zone.occupancyRate * 100).clamp(0, 100)).round();

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12), // Reduced from 16
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min, // Important: prevent overflow
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible( // Added Flexible to prevent overflow
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), // Reduced padding
                            decoration: BoxDecoration(
                              color: zone.color.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              zone.name,
                              style: TextStyle(
                                color: zone.color,
                                fontWeight: FontWeight.bold,
                                fontSize: 12, // Slightly smaller
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 36, // Reduced from 40
                          height: 36,
                          decoration: BoxDecoration(
                            color: zone.color,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_parking_rounded,
                            color: Colors.white,
                            size: 18, // Reduced from 20
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Flexible( // Added Flexible
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$occupancyPercent%',
                            style: TextStyle(
                              fontSize: 24, // Reduced from 28
                              fontWeight: FontWeight.bold,
                              color: zone.color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${zone.availableSpots} / ${zone.totalSpots}',
                            style: TextStyle(
                              fontSize: 12, // Reduced from 14
                              color: Colors.grey[600],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ParkingMapScreen(mall: _mall),
                ),
              );
            },
            icon: const Icon(Icons.map_rounded),
            label: const Text('Посмотреть тепловую карту'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PredictionScreen(mall: _mall),
                ),
              );
            },
            icon: const Icon(Icons.analytics_rounded),
            label: const Text('Прогноз загруженности'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: AppTheme.primaryColor, width: 2),
              foregroundColor: AppTheme.primaryColor,
            ),
          ),
        ),
      ],
    );
  }
}

