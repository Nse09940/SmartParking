import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/shopping_mall.dart';
import '../models/parking_zone.dart';
import '../theme/app_theme.dart';
import 'parking_map_screen.dart';
import 'prediction_screen.dart';

class MallSelectionScreen extends StatefulWidget {
  final String? selectedMallId;

  const MallSelectionScreen({super.key, this.selectedMallId});

  @override
  State<MallSelectionScreen> createState() => _MallSelectionScreenState();
}

class _MallSelectionScreenState extends State<MallSelectionScreen> {
  final ApiService _apiService = ApiService();
  List<ShoppingMall> _malls = [];
  ShoppingMall? _selectedMall;
  bool _isLoading = true;
  DateTime _lastUpdate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadMalls();
  }

  Future<void> _loadMalls() async {
    setState(() => _isLoading = true);

    try {
      final malls = await _apiService.getShoppingMalls();
      setState(() {
        _malls = malls;
        if (widget.selectedMallId != null) {
          _selectedMall = malls.firstWhere(
            (mall) => mall.id == widget.selectedMallId,
            orElse: () => malls.first,
          );
        } else {
          _selectedMall = malls.first;
        }
        _lastUpdate = DateTime.now();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _refreshData() async {
    if (_selectedMall != null) {
      try {
        final updatedMall = await _apiService.getRealTimeUpdate(_selectedMall!.id);
        setState(() {
          _selectedMall = updatedMall;
          _lastUpdate = DateTime.now();

          // Update in the list too
          final index = _malls.indexWhere((m) => m.id == updatedMall.id);
          if (index != -1) {
            _malls[index] = updatedMall;
          }
        });
      } catch (e) {
        // Handle error silently or show snackbar
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Выбор торгового центра'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildMallSelector(),
                if (_selectedMall != null) ...[
                  _buildLastUpdateInfo(),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildOccupancyOverview(),
                          _buildZonesGrid(),
                          _buildActionButtons(),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildMallSelector() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: DropdownButtonFormField<ShoppingMall>(
        value: _selectedMall,
        decoration: InputDecoration(
          labelText: 'Выберите ТЦ',
          prefixIcon: const Icon(Icons.store_rounded),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        items: _malls.map((mall) {
          return DropdownMenuItem(
            value: mall,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  mall.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  mall.address,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }).toList(),
        onChanged: (mall) {
          setState(() {
            _selectedMall = mall;
          });
        },
      ),
    );
  }

  Widget _buildLastUpdateInfo() {
    final timeFormat = DateFormat('HH:mm:ss');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey[100],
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
    final mall = _selectedMall!;
    final occupancyColor = mall.overallOccupancy < 0.5
        ? AppTheme.availableColor
        : mall.overallOccupancy < 0.75
            ? AppTheme.moderateColor
            : AppTheme.fullColor;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Общая загруженность',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: occupancyColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${(mall.overallOccupancy * 100).toInt()}%',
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
                  value: mall.overallOccupancy,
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
                      value: mall.totalSpots.toString(),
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
                      value: mall.occupiedSpots.toString(),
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
                      value: mall.availableSpots.toString(),
                      icon: Icons.check_circle_rounded,
                      color: AppTheme.availableColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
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
    final zones = _selectedMall!.zones;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Парковочные зоны',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: zones.length,
            itemBuilder: (context, index) {
              return _buildZoneCard(zones[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildZoneCard(ParkingZone zone) {
    final occupancyPercent = (zone.occupancyRate * 100).toInt();

    return Card(
      child: InkWell(
        onTap: () {
          _showZoneDetails(zone);
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: zone.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      zone.name,
                      style: TextStyle(
                        color: zone.color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: zone.color,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.local_parking_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    '$occupancyPercent%',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: zone.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${zone.availableSpots} / ${zone.totalSpots}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showZoneDetails(ParkingZone zone) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: zone.color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_parking_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          zone.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          '${(zone.occupancyRate * 100).toInt()}% загружена',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem(
                      'Всего мест',
                      zone.totalSpots.toString(),
                      Icons.grid_view_rounded,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailItem(
                      'Занято',
                      zone.occupiedSpots.toString(),
                      Icons.cancel_rounded,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailItem(
                      'Свободно',
                      zone.availableSpots.toString(),
                      Icons.check_circle_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ParkingMapScreen(mall: _selectedMall!),
                  ),
                );
              },
              icon: const Icon(Icons.map_rounded),
              label: const Text('Посмотреть тепловую карту'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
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
                    builder: (context) => PredictionScreen(mall: _selectedMall!),
                  ),
                );
              },
              icon: const Icon(Icons.analytics_rounded),
              label: const Text('Прогноз загруженности'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: AppTheme.primaryColor, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

