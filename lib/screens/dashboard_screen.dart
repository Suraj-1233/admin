// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/DashboardProvider.dart';
import '../widgets/dashboard_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool loaded = false;
  bool showRevenue = false; // 👈 toggle to show/hide revenue

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!loaded) {
      Provider.of<DashboardProvider>(context, listen: false).loadStats();
      loaded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DashboardProvider>(context);
    final stats = provider.stats;
    final statusCounts = stats['statusCounts'] ?? {};
    final revenue = (stats['revenue'] ?? 0).toDouble();

    return Scaffold(
      appBar: AppBar(title: const Text("Dashboard")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: provider.loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
          onRefresh: () =>
              Provider.of<DashboardProvider>(context, listen: false)
                  .loadStats(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔹 Summary Cards Grid
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    DashboardCard(
                      title: 'Total Orders',
                      value: "${stats['totalOrders'] ?? 0}",
                      icon: Icons.list_alt_outlined,
                      color: Colors.blueAccent,
                    ),

                    // 🌟 Special Revenue Card (with hide/show feature)
                    GestureDetector(
                      onTap: () {
                        setState(() => showRevenue = !showRevenue);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00C853), Color(0xFF64DD17)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.greenAccent.withOpacity(0.4),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.attach_money,
                                size: 32, color: Colors.white),
                            const SizedBox(height: 10),
                            const Text(
                              "Total Revenue",
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 14),
                            ),
                            const SizedBox(height: 6),

                            // 👇 Toggle between hidden and visible revenue
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 400),
                              transitionBuilder: (child, anim) =>
                                  FadeTransition(
                                      opacity: anim, child: child),
                              child: showRevenue
                                  ? Text(
                                "₹${revenue.toStringAsFixed(2)}",
                                key: const ValueKey("visible"),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              )
                                  : const Text(
                                "••••••••",
                                key: ValueKey("hidden"),
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 22,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),

                            const Spacer(),

                            // 👇 Small hint text for user
                            Row(
                              children: [
                                Icon(
                                  showRevenue
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: Colors.white70,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  showRevenue
                                      ? "Tap to hide"
                                      : "Tap to view",
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // 🔹 Status Breakdown Section
                const Text(
                  "Order Status Breakdown",
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: statusCounts.entries.map<Widget>((entry) {
                    final label = entry.key;
                    final count = entry.value;
                    return _statusBox(label, count);
                  }).toList(),
                ),

                const SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    "Last updated: ${DateTime.now().toLocal().toString().split('.')[0]}",
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Provider.of<DashboardProvider>(context, listen: false).loadStats();
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Dashboard data refreshed successfully ✅')));
        },
        label: const Text('Refresh'),
        icon: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _statusBox(String label, int count) {
    final color = _statusColor(label);
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_statusIcon(label), color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 14,
            ),
          ),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  IconData _statusIcon(String status) {
    switch (status.toUpperCase()) {
      case 'PLACED':
        return Icons.shopping_cart;
      case 'PICKUP_ASSIGNED':
        return Icons.delivery_dining;
      case 'PICKED_UP':
        return Icons.local_shipping;
      case 'IN_PROGRESS':
        return Icons.build_circle;
      case 'READY':
        return Icons.check_box;
      case 'OUT_FOR_DELIVERY':
        return Icons.directions_bike;
      case 'DELIVERED':
        return Icons.home;
      case 'CANCELLED':
        return Icons.cancel;
      case 'COMPLETED':
        return Icons.done_all;
      default:
        return Icons.help_outline;
    }
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PLACED':
        return Colors.orange;
      case 'PICKUP_ASSIGNED':
        return Colors.indigo;
      case 'PICKED_UP':
        return Colors.blueAccent;
      case 'IN_PROGRESS':
        return Colors.amber;
      case 'READY':
        return Colors.green;
      case 'OUT_FOR_DELIVERY':
        return Colors.cyan;
      case 'DELIVERED':
        return Colors.teal;
      case 'CANCELLED':
        return Colors.redAccent;
      case 'COMPLETED':
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }
}
