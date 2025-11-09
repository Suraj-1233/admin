import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/api_service.dart';
import '../providers/order_provider.dart';
import '../widgets/order_card.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String statusFilter = 'All';
  String search = '';

  @override
  void initState() {
    super.initState();

    // ✅ Load orders once after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders();
    });
  }

  Future<void> _loadOrders() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    if (!orderProvider.loading) {
      print("🚀 Triggering loadOrders()...");
      await orderProvider.loadOrders();
    }
  }

  Future<void> _onRefresh() async {
    // ✅ Manual refresh (pull to refresh or button)
    print("🔄 Manually refreshing orders...");
    await _loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OrderProvider>(context);
    final orders = provider.orders;
    final filtered = orders.where((o) {
      final statusMatch = statusFilter == 'All' || o.status == statusFilter;
      final searchMatch = o.customerName.toLowerCase().contains(search.toLowerCase()) ||
          o.id.toLowerCase().contains(search.toLowerCase());
      return statusMatch && searchMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Orders"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _onRefresh,
            tooltip: "Reload Orders",
          ),
        ],
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _onRefresh,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search by customer or id',
                      ),
                      onChanged: (v) => setState(() => search = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: statusFilter,
                    items: ['All', ...ApiService.STATUS_LABELS.keys]
                        .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(s),
                    ))
                        .toList(),
                    onChanged: (v) => setState(() => statusFilter = v ?? 'All'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('No orders found'))
                    : RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (c, i) => OrderCard(order: filtered[i]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
