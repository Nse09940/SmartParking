import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/parking_history.dart';
import '../theme/app_theme.dart';

class ParkingHistoryScreen extends StatefulWidget {
  const ParkingHistoryScreen({super.key});

  @override
  State<ParkingHistoryScreen> createState() => _ParkingHistoryScreenState();
}

class _ParkingHistoryScreenState extends State<ParkingHistoryScreen> {
  List<ParkingHistory> _history = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);

    // Mock data
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _history = _getMockHistory();
      _isLoading = false;
    });
  }

  List<ParkingHistory> _getMockHistory() {
    final now = DateTime.now();
    return [
      ParkingHistory(
        id: '1',
        mallId: '1',
        mallName: 'Галерея',
        entryTime: now.subtract(const Duration(hours: 2)),
        exitTime: now.subtract(const Duration(hours: 1)),
        zoneId: 'A',
        zoneName: 'Зона A',
        duration: 1.0,
      ),
      ParkingHistory(
        id: '2',
        mallId: '2',
        mallName: 'Мега Дыбенко',
        entryTime: now.subtract(const Duration(days: 1, hours: 3)),
        exitTime: now.subtract(const Duration(days: 1, hours: 1)),
        zoneId: 'B',
        zoneName: 'Зона B',
        duration: 2.0,
      ),
      ParkingHistory(
        id: '3',
        mallId: '3',
        mallName: 'Невский Центр',
        entryTime: now.subtract(const Duration(days: 2, hours: 4)),
        exitTime: now.subtract(const Duration(days: 2, hours: 2)),
        zoneId: 'C',
        zoneName: 'Зона C',
        duration: 2.0,
      ),
      ParkingHistory(
        id: '4',
        mallId: '1',
        mallName: 'Галерея',
        entryTime: now.subtract(const Duration(days: 5, hours: 1)),
        exitTime: now.subtract(const Duration(days: 5)),
        zoneId: 'D',
        zoneName: 'Зона D',
        duration: 1.0,
      ),
      ParkingHistory(
        id: '5',
        mallId: '4',
        mallName: 'Пулково',
        entryTime: now.subtract(const Duration(days: 7, hours: 5)),
        exitTime: now.subtract(const Duration(days: 7, hours: 2)),
        zoneId: 'A',
        zoneName: 'Зона A',
        duration: 3.0,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 100,
              floating: false,
              pinned: true,
              backgroundColor: AppTheme.backgroundColor,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'История парковок',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppTheme.secondaryColor,
                  ),
                ),
                centerTitle: false,
                titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _buildStats(),
              ),
            ),
            if (_isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_history.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'История парковок пуста',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return _buildHistoryItem(_history[index]);
                    },
                    childCount: _history.length,
                  ),
                ),
              ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
          ],
        ),
      ),
    );
  }

  Widget _buildStats() {
    if (_history.isEmpty) return const SizedBox.shrink();

    final totalVisits = _history.length;
    final totalHours = _history.fold<double>(0, (sum, h) => sum + h.duration);
    final avgDuration = totalHours / totalVisits;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Статистика',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  icon: Icons.local_parking_rounded,
                  label: 'Посещений',
                  value: totalVisits.toString(),
                  color: AppTheme.primaryColor,
                ),
                _buildStatItem(
                  icon: Icons.access_time,
                  label: 'Всего часов',
                  value: totalHours.toStringAsFixed(1),
                  color: AppTheme.moderateColor,
                ),
                _buildStatItem(
                  icon: Icons.trending_up,
                  label: 'Средняя',
                  value: '${avgDuration.toStringAsFixed(1)}ч',
                  color: AppTheme.availableColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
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

  Widget _buildHistoryItem(ParkingHistory history) {
    final dateFormat = DateFormat('d MMM yyyy', 'ru');
    final timeFormat = DateFormat('HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_parking_rounded,
                    color: AppTheme.primaryColor,
                    size: 28,
                  ),
                  Text(
                    history.zoneId,
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    history.mallName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        dateFormat.format(history.entryTime),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${timeFormat.format(history.entryTime)} - ${history.exitTime != null ? timeFormat.format(history.exitTime!) : "Сейчас"}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: history.isActive
                        ? Colors.green.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    history.isActive ? 'Активно' : 'Завершено',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: history.isActive ? Colors.green : Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${history.duration.toStringAsFixed(1)} ч',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

