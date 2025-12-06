import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/shopping_mall.dart';
import '../theme/app_theme.dart';
import 'prediction_screen.dart';

class QuickPredictScreen extends StatefulWidget {
  const QuickPredictScreen({super.key});

  @override
  State<QuickPredictScreen> createState() => _QuickPredictScreenState();
}

class _QuickPredictScreenState extends State<QuickPredictScreen> {
  final ApiService _apiService = ApiService();
  ShoppingMall? _selectedMall;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGallery();
  }

  Future<void> _loadGallery() async {
    setState(() => _isLoading = true);
    try {
      final malls = await _apiService.getShoppingMalls();
      if (mounted) {
        setState(() {
          _selectedMall = malls.firstWhere(
            (m) => m.id == '1',
            orElse: () => malls.first,
          );
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ML Прогноз'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _selectedMall == null
              ? const Center(child: Text('Ошибка загрузки'))
              : PredictionScreen(mall: _selectedMall!),
    );
  }
}

