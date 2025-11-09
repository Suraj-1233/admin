import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order_model.dart';
import '../screens/order_details_screen.dart';
import '../api/api_service.dart'; // ✅ For STATUS_LABELS

class OrderCard extends StatelessWidget {
  final OrderModel order;

  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final label =
        ApiService.STATUS_LABELS[order.status] ?? order.status; // ✅ human label
    final isCancelled = order.status.toUpperCase() == 'CANCELLED';
    final cardColor = isCancelled
        ? Colors.red.shade50
        : Colors.white; // ✅ red tint for cancelled orders

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailsScreen(orderId: order.id),
          ),
        );
      },
      child: Card(
        color: cardColor,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isCancelled ? Colors.redAccent : Colors.transparent,
            width: isCancelled ? 1.2 : 0,
          ),
        ),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Leading Icon
              CircleAvatar(
                backgroundColor: _statusColor(order.status).withOpacity(0.1),
                radius: 24,
                child: Icon(
                  isCancelled ? Icons.cancel_outlined : Icons.local_laundry_service,
                  color: _statusColor(order.status),
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),

              // Order Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Name
                    Text(
                      order.customerName.isNotEmpty
                          ? order.customerName
                          : 'Unknown Customer',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isCancelled ? Colors.red.shade700 : Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Order ID
                    Text(
                      'Order ID: ${order.id.substring(0, 6)}',
                      style: const TextStyle(fontSize: 13, color: Colors.black54),
                    ),

                    if (order.pickupDate != null) ...[
                      const SizedBox(height: 2),
                      Text('Pickup: ${order.pickupDate}',
                          style: const TextStyle(fontSize: 13, color: Colors.black54)),
                    ],
                    if (order.deliveryDate != null) ...[
                      const SizedBox(height: 2),
                      Text('Delivery: ${order.deliveryDate}',
                          style: const TextStyle(fontSize: 13, color: Colors.black54)),
                    ],

                    const SizedBox(height: 6),

                    // ✅ Status + Date
                    Row(
                      children: [
                        Chip(
                          label: Text(
                            label,
                            style: const TextStyle(fontSize: 12, color: Colors.white),
                          ),
                          backgroundColor: _statusColor(order.status),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat.yMMMd().format(order.createdAt),
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Amount
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${order.totalAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isCancelled ? Colors.redAccent : Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                ],
              ),
            ],
          ),
        ),
      ),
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
      case 'COMPLETED':
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }
}
