import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/order_model.dart';
import '../providers/order_provider.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen>
    with SingleTickerProviderStateMixin {
  OrderModel? order;
  bool saving = false;
  bool cancelling = false;
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = Provider.of<OrderProvider>(context, listen: false);
    order = provider.getById(widget.orderId);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ✅ Local popup
  void _showLocalPopup(String message, {Color background = Colors.teal}) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 80,
        left: 0,
        right: 0,
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: AnimatedOpacity(
              opacity: 1,
              duration: const Duration(milliseconds: 300),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                margin: const EdgeInsets.symmetric(horizontal: 40),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 2), overlayEntry.remove);
  }

  @override
  Widget build(BuildContext context) {
    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const Center(child: Text('Order not found')),
      );
    }

    final provider = Provider.of<OrderProvider>(context);
    final statuses = provider.getStatusSteps();
    final currentIndex = statuses.indexOf(order!.status);
    final isCancelled = order!.status.toUpperCase() == 'CANCELLED';
    final isFinal =
        order!.status.toUpperCase() == 'COMPLETED' || isCancelled;
    final nextStatus = currentIndex < statuses.length - 1
        ? statuses[currentIndex + 1]
        : null;

    if (isCancelled) _controller.forward();

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order!.id.substring(0, 6)}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: Text(order!.status,
                  style: const TextStyle(color: Colors.white)),
              backgroundColor: _statusColor(order!.status),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isFinal)
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: cancelling
                      ? null
                      : () async {
                    final confirmed = await _showCancelDialog(context);
                    if (confirmed) {
                      setState(() => cancelling = true);
                      final ok =
                      await provider.cancelOrder(context, order!.id);
                      setState(() => cancelling = false);

                      if (ok) {
                        setState(() => order = provider.getById(order!.id));
                        _showLocalPopup(
                          "Order cancelled successfully ✅",
                          background: Colors.redAccent,
                        );
                      } else {
                        _showLocalPopup(
                          "Failed to cancel order ❌",
                          background: Colors.redAccent,
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  icon: cancelling
                      ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                      : const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel Order'),
                ),
              ),

            const SizedBox(height: 10),
            _sectionTitle('Customer Information'),
            _infoRow('Customer Name', order!.customerName),
            _infoRow('User ID', order!.userId),
            _infoRow(
                'Created', DateFormat.yMMMd().add_jm().format(order!.createdAt)),
            if (order!.updatedAt != null)
              _infoRow('Updated',
                  DateFormat.yMMMd().add_jm().format(order!.updatedAt!)),

            const Divider(height: 28),
            _sectionTitle('Schedule'),
            _infoRow('Pickup Date', order!.pickupDate ?? '-'),
            _infoRow('Delivery Date', order!.deliveryDate ?? '-'),

            const Divider(height: 28),
            _sectionTitle('Services'),

            if (order!.items.isEmpty)
              const Text('No services found.')
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: order!.items
                    .expand<Widget>((item) => (item.services ?? [])
                    .map<Widget>((service) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F1FF),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🧺 Service Header
                        Row(
                          children: [
                            const Text('🧺',
                                style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 8),
                            Text(
                              service.serviceName ??
                                  'Unnamed Service',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.purple,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Item card inside service
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color:
                                Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name ?? 'Unnamed Item',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "x${item.quantity ?? '-'} • Qty: ${item.quantity ?? '-'}",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                "₹${service.price?.toStringAsFixed(2) ?? '0.00'}",
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Colors.purple,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )))
                    .toList(),
              ),

            const Divider(height: 28),
            _sectionTitle('Pricing & Notes'),
            _infoRow('Total Amount',
                '₹${order!.totalAmount.toStringAsFixed(2)}',
                bold: true,
                color: Colors.teal),
            _infoRow('Note', order!.note ?? 'No notes provided'),

            const Divider(height: 28),
            _sectionTitle('Address Info'),
            Text(
              order?.addressSnapshot != null
                  ? "${order!.addressSnapshot!.fullName ?? ''}\n"
                  "${order!.addressSnapshot!.flatBuilding ?? ''}, ${order!.addressSnapshot!.areaStreet ?? ''}\n"
                  "${order!.addressSnapshot!.city ?? ''} - ${order!.addressSnapshot!.pincode ?? ''}\n"
                  "📞 ${order!.addressSnapshot!.mobileNumber ?? ''}"
                  : "No address snapshot available",
              style: const TextStyle(
                  fontSize: 15, color: Colors.black87, height: 1.4),
            ),

            const SizedBox(height: 32),
            _sectionTitle('Order Progress'),
            _buildStepper(statuses, currentIndex, isCancelled),

            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isFinal || nextStatus == null || saving
                        ? null
                        : () async {
                      setState(() => saving = true);
                      final ok = await provider.updateStatus(
                          context, order!.id, nextStatus!);
                      setState(() => saving = false);
                      if (ok) {
                        setState(() => order = provider.getById(order!.id));
                        _showLocalPopup("Status updated successfully ✅",
                            background: Colors.teal);
                      } else {
                        _showLocalPopup("Failed to update status ❌",
                            background: Colors.redAccent);
                      }
                    },
                    icon: saving
                        ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      isFinal ? 'Completed' : 'Next: ${nextStatus ?? 'Done'}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Close'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _showCancelDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order?'),
        content: const Text(
            'Are you sure you want to cancel this order? This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    ) ??
        false;
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Colors.black87),
    ),
  );

  Widget _infoRow(String label, String value,
      {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 15, color: Colors.black54)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 15,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: color ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepper(List<String> steps, int current, bool isCancelled) {
    List<String> visibleSteps;

    if (isCancelled) {
      final prev = order!.previousStatus ??
          (current >= 0 && current < steps.length
              ? steps[current]
              : steps.first);
      int cutoffIndex = steps.indexOf(prev);
      if (cutoffIndex == -1) cutoffIndex = 0;
      visibleSteps = [...steps.sublist(0, cutoffIndex + 1), 'CANCELLED'];
    } else {
      visibleSteps = steps.sublist(0, current + 1);
    }

    return Column(
      children: visibleSteps.asMap().entries.map((entry) {
        final index = entry.key;
        final text = entry.value;
        final isLast = index == visibleSteps.length - 1;
        final isCancelledStep = isCancelled && text == 'CANCELLED';

        Color color;
        IconData icon;

        if (isCancelledStep) {
          color = Colors.red;
          icon = Icons.cancel;
        } else if (index <= current) {
          color = Colors.teal;
          icon = Icons.check_circle;
        } else {
          color = Colors.grey.shade400;
          icon = Icons.radio_button_unchecked;
        }

        final stepWidget = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Icon(icon, color: color),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 40,
                    color: (isCancelled &&
                        index == visibleSteps.length - 2)
                        ? Colors.red
                        : (index < current
                        ? Colors.teal
                        : Colors.grey.shade300),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  text,
                  style: TextStyle(
                    color: color,
                    fontWeight: index <= current
                        ? FontWeight.bold
                        : FontWeight.normal,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        );

        return isCancelledStep
            ? FadeTransition(opacity: _fadeAnim, child: stepWidget)
            : stepWidget;
      }).toList(),
    );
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
