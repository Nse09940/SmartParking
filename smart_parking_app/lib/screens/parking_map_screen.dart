import 'package:flutter/material.dart';
import '../models/shopping_mall.dart';
import '../models/parking_zone.dart';
import '../theme/app_theme.dart';

class ParkingMapScreen extends StatefulWidget {
  final ShoppingMall mall;

  const ParkingMapScreen({super.key, required this.mall});

  @override
  State<ParkingMapScreen> createState() => _ParkingMapScreenState();
}

class _ParkingMapScreenState extends State<ParkingMapScreen> {
  ParkingZone? _selectedZone;
  bool _showLegend = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mall.name),
        actions: [
          IconButton(
            icon: Icon(_showLegend ? Icons.visibility : Icons.visibility_off),
            onPressed: () {
              setState(() {
                _showLegend = !_showLegend;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showLegend) _buildLegend(),
          Expanded(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 3.0,
              child: Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: _buildParkingMap(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_selectedZone != null) _buildZoneInfo(),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Легенда',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLegendItem('Мало', AppTheme.availableColor, '< 33%'),
              _buildLegendItem('Средне', AppTheme.moderateColor, '33-66%'),
              _buildLegendItem('Много', AppTheme.fullColor, '> 66%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, String range) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
            Text(
              range,
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildParkingMap() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Entrance indicator
          _buildEntrance(),
          const SizedBox(height: 20),

          // Parking zones in 2x2 grid
          Row(
            children: [
              Column(
                children: [
                  _buildZoneSection(widget.mall.zones[0]), // Zone A
                  const SizedBox(height: 16),
                  _buildZoneSection(widget.mall.zones[2]), // Zone C
                ],
              ),
              const SizedBox(width: 16),
              Column(
                children: [
                  _buildZoneSection(widget.mall.zones[1]), // Zone B
                  const SizedBox(height: 16),
                  _buildZoneSection(widget.mall.zones[3]), // Zone D
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),
          // Exit indicator
          _buildExit(),
        ],
      ),
    );
  }

  Widget _buildEntrance() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.green[700],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_downward, color: Colors.white, size: 20),
          SizedBox(width: 8),
          Text(
            'ВХОД',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          SizedBox(width: 8),
          Icon(Icons.arrow_downward, color: Colors.white, size: 20),
        ],
      ),
    );
  }

  Widget _buildExit() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.blue[700],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_upward, color: Colors.white, size: 20),
          SizedBox(width: 8),
          Text(
            'ВЫХОД',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          SizedBox(width: 8),
          Icon(Icons.arrow_upward, color: Colors.white, size: 20),
        ],
      ),
    );
  }

  Widget _buildZoneSection(ParkingZone zone) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedZone = zone;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _selectedZone?.id == zone.id
                ? AppTheme.primaryColor
                : Colors.grey[300]!,
            width: _selectedZone?.id == zone.id ? 3 : 1,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Zone header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: zone.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    zone.name,
                    style: TextStyle(
                      color: zone.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${zone.availableSpots}/${zone.totalSpots}',
                    style: TextStyle(
                      color: zone.color,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Parking spots grid (5x5 for visualization)
            _buildParkingSpotsGrid(zone),
          ],
        ),
      ),
    );
  }

  Widget _buildParkingSpotsGrid(ParkingZone zone) {
    final rows = 5;
    final cols = 5;
    final totalSpots = rows * cols;
    final occupiedCount = (totalSpots * zone.occupancyRate).round();

    return Column(
      children: List.generate(rows, (row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(cols, (col) {
              final spotIndex = row * cols + col;
              final isOccupied = spotIndex < occupiedCount;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _buildParkingSpot(isOccupied, zone.color),
              );
            }),
          ),
        );
      }),
    );
  }

  Widget _buildParkingSpot(bool isOccupied, Color zoneColor) {
    return Container(
      width: 30,
      height: 40,
      decoration: BoxDecoration(
        color: isOccupied ? zoneColor.withOpacity(0.8) : Colors.white,
        border: Border.all(
          color: isOccupied ? zoneColor : Colors.grey[400]!,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Icon(
          isOccupied ? Icons.directions_car : Icons.check,
          size: 16,
          color: isOccupied ? Colors.white : Colors.grey[400],
        ),
      ),
    );
  }

  Widget _buildZoneInfo() {
    final zone = _selectedZone!;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: zone.color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_parking_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        zone.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        '${(zone.occupancyRate * 100).toInt()}% занято',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    _selectedZone = null;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: zone.occupancyRate,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(zone.color),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildZoneStat(
                'Всего',
                zone.totalSpots.toString(),
                Icons.grid_view_rounded,
              ),
              _buildZoneStat(
                'Занято',
                zone.occupiedSpots.toString(),
                Icons.cancel_rounded,
              ),
              _buildZoneStat(
                'Свободно',
                zone.availableSpots.toString(),
                Icons.check_circle_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildZoneStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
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
}

