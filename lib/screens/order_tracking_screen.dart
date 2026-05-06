import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});
  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // Pehli baar data fetch karo
    _fetchData();

    // Har 30 second mein auto refresh
    _timer = Timer.periodic(Duration(seconds: 30), (timer) {
      _fetchData();
    });
  }

  void _fetchData() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final order = Provider.of<OrderProvider>(context, listen: false);
    order.fetchOrders(auth); // PHP se latest data lo
  }

  @override
  void dispose() {
    _timer?.cancel(); // timer band karo
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('My Orders'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          // Manual refresh button
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _fetchData,
          ),
        ],
      ),
      body: orderProvider.loading
          ? Center(child: CircularProgressIndicator())
          : orderProvider.orders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_bag_outlined,
                          size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Koi order nahi hai',
                          style: TextStyle(fontSize: 18, color: Colors.grey)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  // Pull to refresh
                  onRefresh: () async => _fetchData(),
                  child: ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: orderProvider.orders.length,
                    itemBuilder: (ctx, i) {
                      final order = orderProvider.orders[i];
                      return _OrderCard(order: order);
                    },
                  ),
                ),
    );
  }
}

// ── Order Card ─────────────────────────────────
class _OrderCard extends StatelessWidget {
  final dynamic order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final tracking = order['tracking'] as List;

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Order Header ──────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order #${order['id']}',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                _StatusChip(status: order['tracking_status'] ?? 'Order Placed'),
              ],
            ),
            SizedBox(height: 4),
            Text('\$${order['total']}',
                style: TextStyle(
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
            Text('${order['created_at']}',
                style: TextStyle(color: Colors.grey, fontSize: 12)),

            Divider(height: 20),

            // ── Items ─────────────────────────
            Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            ...(order['items'] as List).map((item) => Text(
                  '• ${item['name']} x${item['qty']}',
                  style: TextStyle(fontSize: 13),
                )),

            Divider(height: 20),

            // ── Tracking Timeline ─────────────
            Text('Tracking:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            _TrackingTimeline(tracking: tracking),
          ],
        ),
      ),
    );
  }
}

// ── Status Chip ────────────────────────────────
class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  Color _getColor() {
    switch (status) {
      case 'Order Placed':
        return Colors.blue;
      case 'Confirmed':
        return Colors.orange;
      case 'Shipped':
        return Colors.purple;
      case 'Out for Delivery':
        return Colors.amber;
      case 'Delivered':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _getColor().withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _getColor()),
      ),
      child: Text(
        status,
        style: TextStyle(
            color: _getColor(), fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// ── Tracking Timeline ──────────────────────────
class _TrackingTimeline extends StatelessWidget {
  final List tracking;
  const _TrackingTimeline({required this.tracking});

  // Sab possible steps
  static const List<Map<String, dynamic>> allSteps = [
    {'status': 'Order Placed', 'icon': Icons.shopping_cart},
    {'status': 'Confirmed', 'icon': Icons.check_circle},
    {'status': 'Shipped', 'icon': Icons.local_shipping},
    {'status': 'Out for Delivery', 'icon': Icons.delivery_dining},
    {'status': 'Delivered', 'icon': Icons.home},
  ];

  bool _isDone(String status, List tracking) {
    return tracking.any((t) => t['status'] == status);
  }

  String _getTime(String status, List tracking) {
    final found = tracking.firstWhere(
      (t) => t['status'] == status,
      orElse: () => null,
    );
    return found != null ? found['updated_at'] ?? '' : '';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: allSteps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isLast = index == allSteps.length - 1;
        final isDone = _isDone(step['status'], tracking);
        final time = _getTime(step['status'], tracking);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Circle + Line ────────────────
            Column(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor:
                      isDone ? Colors.deepPurple : Colors.grey.shade300,
                  child: Icon(
                    step['icon'] as IconData,
                    color: isDone ? Colors.white : Colors.grey,
                    size: 18,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 45,
                    color: isDone ? Colors.deepPurple : Colors.grey.shade300,
                  ),
              ],
            ),

            SizedBox(width: 12),

            // ── Text ─────────────────────────
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 4, bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step['status'],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDone ? Colors.black : Colors.grey,
                      ),
                    ),
                    if (isDone && time.isNotEmpty)
                      Text(
                        time,
                        style: TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                    if (!isDone)
                      Text(
                        'Pending...',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ),

            // ── Done Icon ────────────────────
            if (isDone)
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Icon(Icons.check_circle, color: Colors.green, size: 18),
              ),
          ],
        );
      }).toList(),
    );
  }
}
