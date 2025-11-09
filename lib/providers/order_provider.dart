import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/api_service.dart';
import '../models/order_model.dart';
import 'i_provider.dart';

class OrderProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  List<OrderModel> _orders = [];
  bool loading = false;

  List<OrderModel> get orders => _orders;

  Future<void> loadOrders() async {
    loading = true;
    notifyListeners();
    _orders = await _api.getAllOrders();
    loading = false;
    notifyListeners();
  }

  OrderModel? getById(String id) {
    try {
      return _orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  List<String> getStatusSteps() => ApiService.STATUS_STEPS.cast<String>();

  // ✅ Update status with popup
  Future<bool> updateStatus(BuildContext context, String orderId, String newStatus) async {
    final ui = Provider.of<UiProvider>(context, listen: false);
    ui.showLoader("Updating status...");

    try {
      final ok = await _api.updateOrderStatus(orderId, newStatus);
      if (!ok) {
        ui.showPopup("Failed to update status ❌", color: Colors.redAccent);
        return false;
      }

      final idx = _orders.indexWhere((o) => o.id == orderId);
      if (idx != -1) {
        _orders[idx] = _orders[idx].copyWith(status: newStatus);
        notifyListeners();
      }

      ui.showPopup("Order status updated ✅", color: Colors.green);
      return true;
    } finally {
      ui.hideLoader();
    }
  }

  // ✅ Cancel order with popup
  Future<bool> cancelOrder(BuildContext context, String orderId) async {
    final ui = Provider.of<UiProvider>(context, listen: false);
    ui.showLoader("Cancelling order...");

    try {
      final ok = await _api.cancelOrder(orderId);
      if (!ok) {
        ui.showPopup("Failed to cancel order ❌", color: Colors.redAccent);
        return false;
      }

      final idx = _orders.indexWhere((o) => o.id == orderId);
      if (idx != -1) {
        _orders[idx] = _orders[idx].copyWith(status: "CANCELLED");
        notifyListeners();
      }

      ui.showPopup("Order cancelled successfully 🟠", color: Colors.orange);
      return true;
    } catch (e) {
      ui.showPopup("Error: $e", color: Colors.redAccent);
      return false;
    } finally {
      ui.hideLoader();
    }
  }
}
