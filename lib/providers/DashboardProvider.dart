// lib/providers/dashboard_provider.dart
import 'package:flutter/material.dart';

import '../api/api_service.dart';

class DashboardProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  bool loading = false;
  Map<String, dynamic> stats = {};

  Future<void> loadStats() async {
    loading = true;
    notifyListeners();
    try {
      stats = await _api.fetchDashboardStats();
    } catch (e) {
      stats = {};
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
