import 'package:flutter/material.dart';
import '../models/service_model.dart';
import '../models/item_model.dart';
import '../models/pricing_model.dart';
import '../api/api_service.dart';

class ServiceManagementProvider extends ChangeNotifier {
  List<ServiceModel> services = [];
  List<ItemModel> items = [];
  List<PricingModel> pricing = [];

  bool loading = false;

  Future<void> loadAll() async {
    loading = true;
    notifyListeners();
    try {
      final s = await ApiService.getServices();
      final it = await ApiService.getItems();
      final p = await ApiService.getAllPricing();
      services = s;
      items = it;
      pricing = p;
    } catch (e) {
      // handle error (log)
      print('Load error: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // Services
  Future<bool> addService(ServiceModel s) async {
    try {
      final created = await ApiService.addService(s);
      services.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      print('addService error: $e');
      return false;
    }
  }

  Future<bool> updateService(ServiceModel s) async {
    try {
      final updated = await ApiService.updateService(s);
      final idx = services.indexWhere((e) => e.id == updated.id);
      if (idx != -1) services[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      print('updateService error: $e');
      return false;
    }
  }

  Future<bool> deleteService(String id) async {
    try {
      final ok = await ApiService.deleteService(id);
      if (ok) {
        services.removeWhere((s) => s.id == id);
        // also remove related pricing entries locally
        pricing.removeWhere((p) => p.serviceId == id);
        notifyListeners();
      }
      return ok;
    } catch (e) {
      print('deleteService error: $e');
      return false;
    }
  }

  // Items
  Future<bool> addItem(ItemModel it) async {
    try {
      final created = await ApiService.addItem(it);
      items.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      print('addItem error: $e');
      return false;
    }
  }

  Future<bool> updateItem(ItemModel it) async {
    try {
      final updated = await ApiService.updateItem(it);
      final idx = items.indexWhere((e) => e.id == updated.id);
      if (idx != -1) items[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      print('updateItem error: $e');
      return false;
    }
  }

  Future<bool> deleteItem(String id) async {
    try {
      final ok = await ApiService.deleteItem(id);
      if (ok) {
        items.removeWhere((s) => s.id == id);
        pricing.removeWhere((p) => p.itemId == id);
        notifyListeners();
      }
      return ok;
    } catch (e) {
      print('deleteItem error: $e');
      return false;
    }
  }

  // Pricing
  Future<bool> addPricing(PricingModel p) async {
    try {
      final created = await ApiService.addPricing(p);
      pricing.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      print('addPricing error: $e');
      return false;
    }
  }

  Future<bool> updatePricing(String id, PricingModel p) async {
    try {
      final updated = await ApiService.updatePricing(id, p);
      final idx = pricing.indexWhere((e) => e.id == updated.id);
      if (idx != -1) pricing[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      print('updatePricing error: $e');
      return false;
    }
  }

  Future<bool> deletePricing(String id) async {
    try {
      final ok = await ApiService.deletePricing(id);
      if (ok) {
        pricing.removeWhere((p) => p.id == id);
        notifyListeners();
      }
      return ok;
    } catch (e) {
      print('deletePricing error: $e');
      return false;
    }
  }
}
