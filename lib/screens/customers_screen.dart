import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import 'order_details_screen.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  bool hideAmounts = true; // 👈 hide total spent by default

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OrderProvider>(context);
    final orders = provider.orders;

    // Group orders by customer
    final Map<String, Map<String, dynamic>> map = {};
    for (var o in orders) {
      final name = o.customerName.isNotEmpty ? o.customerName : "Unknown";
      if (!map.containsKey(name)) {
        map[name] = {
          'orderCount': 0,
          'totalSpent': 0.0,
          'lastOrder': o.createdAt,
        };
      }
      map[name]!['orderCount'] += 1;
      map[name]!['totalSpent'] += o.totalAmount;
      if (o.createdAt.isAfter(map[name]!['lastOrder'])) {
        map[name]!['lastOrder'] = o.createdAt;
      }
    }

    // Sort by last order date (latest first)
    final customers = map.entries
        .map((e) => {
      'name': e.key,
      'orderCount': e.value['orderCount'],
      'totalSpent': e.value['totalSpent'],
      'lastOrder': e.value['lastOrder'],
    })
        .toList()
      ..sort((a, b) =>
          (b['lastOrder'] as DateTime).compareTo(a['lastOrder'] as DateTime));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: [
          IconButton(
            tooltip: hideAmounts ? "Show total spent" : "Hide total spent",
            icon: Icon(
              hideAmounts ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: Colors.white,
            ),
            onPressed: () => setState(() => hideAmounts = !hideAmounts),
          ),
        ],
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(12),
        child: customers.isEmpty
            ? const Center(child: Text("No customers found"))
            : ListView.builder(
          itemCount: customers.length,
          itemBuilder: (context, i) {
            final cu = customers[i];
            final dateStr = DateFormat("dd MMM yyyy, hh:mm a")
                .format(cu['lastOrder']);
            final spent = (cu['totalSpent'] as double);

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.teal.shade100,
                  child: Text(
                    cu['name'][0].toUpperCase(),
                    style: const TextStyle(
                        color: Colors.teal,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(
                  cu['name'],
                  style:
                  const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Orders: ${cu['orderCount']} • Last: $dateStr',
                  style: const TextStyle(fontSize: 13),
                ),
                trailing: Text(
                  hideAmounts
                      ? "••••"
                      : "₹${spent.toStringAsFixed(2)}",
                  style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 15),
                ),
                onTap: () {
                  final custOrders = orders
                      .where(
                          (o) => o.customerName == cu['name'])
                      .toList();

                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.white,
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16)),
                    ),
                    builder: (_) => _CustomerOrdersSheet(
                      name: cu['name'],
                      orders: custOrders,
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

// 🔹 Bottom Sheet for Customer Orders
class _CustomerOrdersSheet extends StatelessWidget {
  final String name;
  final List orders;
  const _CustomerOrdersSheet({
    required this.name,
    required this.orders,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(10)),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Orders for $name',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 0),
            Expanded(
              child: ListView.separated(
                itemCount: orders.length,
                separatorBuilder: (_, __) => const Divider(height: 0),
                itemBuilder: (ctx, idx) {
                  final o = orders[idx];
                  return ListTile(
                    title: Text("Order #${o.id.substring(0, 6)}"),
                    subtitle: Text("Status: ${o.status}"),
                    trailing: Text(
                      "₹${o.totalAmount.toStringAsFixed(2)}",
                      style: const TextStyle(
                          color: Colors.teal, fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              OrderDetailsScreen(orderId: o.id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
