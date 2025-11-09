import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order_model.dart';
import '../screens/login_screen.dart';
import '../utils/session.dart';
import '../models/service_model.dart';
import '../models/item_model.dart';
import '../models/pricing_model.dart';
import 'package:flutter/material.dart';

class ApiService {
  // static const String baseUrl = 'http://localhost:8080/api';
  // static const String baseUrl = 'http://10.0.2.2:8080/api';
  static const String baseUrl = 'http://3.94.103.35:8080/api';


  /// Common headers
  static Future<Map<String, String>> _headers() async {
    final token = await Session.getToken();
    if (token == null || token.isEmpty) {
      print("⚠️ No auth token found — user may not be logged in");
    }

    return {
      'Authorization': 'Bearer ${token ?? ''}',
      'Content-Type': 'application/json',
    };
  }

  // -------------------------------------------------------------------------
  // AUTH / SESSION
  // -------------------------------------------------------------------------

  static Future<Map<String, dynamic>?> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/loginAdmin');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print('⚠️ Login failed: ${response.body}');
      return null;
    }
  }

  static Future<bool> updateFcmToken(String fcmToken) async {
    final url = Uri.parse('$baseUrl/token/update');
    final headers = await _headers();
    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode({'fcmToken': fcmToken}),
    );

    if (response.statusCode == 200) {
      print('✅ FCM token updated on backend');
      return true;
    } else {
      print('⚠️ Failed to update FCM token: ${response.body}');
      return false;
    }
  }

  // -------------------------------------------------------------------------
  // ORDERS
  // -------------------------------------------------------------------------

   Future<List<OrderModel>> getAllOrders() async {
    final url = Uri.parse('$baseUrl/orders');
    final headers = await _headers();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final List jsonList = jsonDecode(response.body);
      return jsonList.map((e) => OrderModel.fromJson(e)).toList();
    } else {
      print('⚠️ Failed to fetch orders: ${response.body}');
      return [];
    }
  }


   Future<bool> updateOrderStatus(String orderId, String status) async {
    final url = Uri.parse('$baseUrl/orders/$orderId/status?status=$status');
    final headers = await _headers();
    final response = await http.put(url, headers: headers);

    if (response.statusCode == 200) {
      print('✅ Order status updated');
      return true;
    } else {
      print('⚠️ Failed to update order: ${response.body}');
      return false;
    }
  }

  // -------------------------------------------------------------------------
  // SERVICES CRUD
  // -------------------------------------------------------------------------

  static Future<List<ServiceModel>> getServices() async {
    final url = Uri.parse('$baseUrl/laundry-services');
    final headers = await _headers();
    final res = await http.get(url, headers: headers);

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final list = body is List ? body : (body['data'] ?? body);
      return (list as List).map((e) => ServiceModel.fromJson(e)).toList();
    } else {
      print('⚠️ Failed to fetch services: ${res.body}');
      return [];
    }
  }

  static Future<ServiceModel> addService(ServiceModel s) async {
    final url = Uri.parse('$baseUrl/laundry-services');
    final headers = await _headers();
    final res = await http.post(url, headers: headers, body: jsonEncode(s.toJson()));

    if (res.statusCode == 200 || res.statusCode == 201) {
      print('✅ Service added successfully');
      return ServiceModel.fromJson(jsonDecode(res.body));
    } else {
      throw Exception('⚠️ Failed to add service: ${res.body}');
    }
  }

  static Future<ServiceModel> updateService(ServiceModel s) async {
    final url = Uri.parse('$baseUrl/laundry-services/${s.id}');
    final headers = await _headers();
    final res = await http.put(url, headers: headers, body: jsonEncode(s.toJson()));

    if (res.statusCode == 200) {
      print('✅ Service updated');
      return ServiceModel.fromJson(jsonDecode(res.body));
    } else {
      throw Exception('⚠️ Failed to update service: ${res.body}');
    }
  }

  static Future<bool> deleteService(String id) async {
    final url = Uri.parse('$baseUrl/laundry-services/$id');
    final headers = await _headers();
    final res = await http.delete(url, headers: headers);
    return res.statusCode == 200 || res.statusCode == 204;
  }

  // -------------------------------------------------------------------------
  // ITEMS CRUD
  // -------------------------------------------------------------------------

  static Future<List<ItemModel>> getItems() async {
    final url = Uri.parse('$baseUrl/items');
    final headers = await _headers();
    final res = await http.get(url, headers: headers);

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final list = body is List ? body : (body['data'] ?? body);
      return (list as List).map((e) => ItemModel.fromJson(e)).toList();
    } else {
      print('⚠️ Failed to fetch items: ${res.body}');
      return [];
    }
  }

  static Future<ItemModel> addItem(ItemModel i) async {
    final url = Uri.parse('$baseUrl/items');
    final headers = await _headers();
    final res = await http.post(url, headers: headers, body: jsonEncode(i.toJson()));

    if (res.statusCode == 201 || res.statusCode == 200) {
      print('✅ Item added');
      return ItemModel.fromJson(jsonDecode(res.body));
    } else {
      throw Exception('⚠️ Failed to add item: ${res.body}');
    }
  }

  static Future<ItemModel> updateItem(ItemModel i) async {
    final url = Uri.parse('$baseUrl/items/${i.id}');
    final headers = await _headers();
    final res = await http.put(url, headers: headers, body: jsonEncode(i.toJson()));

    if (res.statusCode == 200) {
      print('✅ Item updated');
      return ItemModel.fromJson(jsonDecode(res.body));
    } else {
      throw Exception('⚠️ Failed to update item: ${res.body}');
    }
  }

  static Future<bool> deleteItem(String id) async {
    final url = Uri.parse('$baseUrl/items/$id');
    final headers = await _headers();
    final res = await http.delete(url, headers: headers);
    return res.statusCode == 200 || res.statusCode == 204;
  }

  // -------------------------------------------------------------------------
  // PRICING CRUD
  // -------------------------------------------------------------------------

  static Future<List<PricingModel>> getAllPricing() async {
    final url = Uri.parse('$baseUrl/pricing/all');
    final headers = await _headers();
    final res = await http.get(url, headers: headers);

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final list = body is List ? body : (body['data'] ?? body);
      return (list as List).map((e) => PricingModel.fromJson(e)).toList();
    } else {
      print('⚠️ Failed to fetch pricing: ${res.body}');
      return [];
    }
  }

  static Future<PricingModel> addPricing(PricingModel p) async {
    final url = Uri.parse('$baseUrl/pricing/add');
    final headers = await _headers();
    final res = await http.post(url, headers: headers, body: jsonEncode(p.toJson()));

    if (res.statusCode == 200 || res.statusCode == 201) {
      print('✅ Pricing added');
      return PricingModel.fromJson(jsonDecode(res.body));
    } else {
      throw Exception('⚠️ Failed to add pricing: ${res.body}');
    }
  }

  static Future<PricingModel> updatePricing(String id, PricingModel p) async {
    final url = Uri.parse('$baseUrl/pricing/update/$id');
    final headers = await _headers();
    final res = await http.put(url, headers: headers, body: jsonEncode(p.toJson()));

    if (res.statusCode == 200) {
      print('✅ Pricing updated');
      return PricingModel.fromJson(jsonDecode(res.body));
    } else {
      throw Exception('⚠️ Failed to update pricing: ${res.body}');
    }
  }

  static Future<bool> deletePricing(String id) async {
    final url = Uri.parse('$baseUrl/pricing/$id');
    final headers = await _headers();
    final res = await http.delete(url, headers: headers);
    return res.statusCode == 200 || res.statusCode == 204;
  }


  Future<Map<String, dynamic>> fetchDashboardStats() async {
    final url = Uri.parse("$baseUrl/dashboard/stats");
    final headers = await _headers();

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map<String, dynamic>) {
        return data;
      } else {
        throw Exception("Unexpected data format from dashboard API");
      }
    } else {
      print('⚠️ Dashboard stats fetch failed: ${response.body}');
      throw Exception("Failed to load dashboard stats (code: ${response.statusCode})");
    }
  }


  /// ✅ Cancel an order
  Future<bool> cancelOrder(String orderId) async {
    final url = Uri.parse('$baseUrl/orders/$orderId/cancel');
    final headers = await _headers();
    final response = await http.put(url, headers: headers);

    if (response.statusCode == 200) {
      print('✅ Order cancelled successfully');
      return true;
    } else {
      print('⚠️ Failed to cancel order: ${response.body}');
      return false;
    }
  }

  static const STATUS_LABELS = {
    'PLACED': 'Pending',
    'PICKUP_ASSIGNED': 'Pickup Assigned',
    'PICKED_UP': 'Picked Up',
    'IN_PROGRESS': 'Washing',
    'READY': 'Ready',
    'OUT_FOR_DELIVERY': 'Out for Delivery',
    'DELIVERED': 'Delivered',
    'CANCELLED': 'Cancelled',
    'COMPLETED': 'Completed',
  };

  static const STATUS_STEPS = [
    'PLACED',
    'PICKUP_ASSIGNED',
    'PICKED_UP',
    'IN_PROGRESS',
    'READY',
    'OUT_FOR_DELIVERY',
    'DELIVERED',

    'COMPLETED',
  ];


  /// Handles unauthorized (401) responses globally
  static Future<void> _handleUnauthorized(BuildContext context) async {
    print('⚠️ Unauthorized (401) detected — redirecting to LoginScreen');

    await Session.clearToken(); // Clear saved session/token

    // Avoid multiple navigations
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) =>  LoginScreen()),
            (route) => false,
      );
    }
  }


}
