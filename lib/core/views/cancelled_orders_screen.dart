import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app_1/core/controller/order_controller.dart';
import 'package:test_app_1/core/models/current_order.dart';

class CancelledOrdersScreen extends StatelessWidget {
  const CancelledOrdersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final OrderController orderController = Get.find<OrderController>();
    
    // Fetch cancelled orders when screen is first opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (orderController.cancelledOrders.isEmpty) {
        orderController.fetchCancelledOrders();
      }
    });

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Cancelled Orders'),
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.refresh),
      //       onPressed: () {
      //         orderController.fetchCancelledOrders();
      //       },
      //     ),
      //   ],
      // ),
      body: Obx(() {
        // Show loading indicator for initial load
        if (orderController.isCancelledOrdersLoading.value && orderController.cancelledOrders.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Show empty state
        if (orderController.cancelledOrders.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => orderController.fetchCancelledOrders(),
            child: ListView(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.cancel_outlined,
                          size: 80,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No cancelled orders found',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Pull down to refresh or check back later',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            orderController.fetchCancelledOrders();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Refresh'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Show list of cancelled orders
        return RefreshIndicator(
          onRefresh: () => orderController.fetchCancelledOrders(),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: orderController.cancelledOrders.length,
                  itemBuilder: (context, index) {
                    final order = orderController.cancelledOrders[index];
                    return CancelledOrderCard(order: order);
                  },
                ),
              ),
              // Load More button
              if (orderController.hasMoreCancelledOrders.value)
                Container(
                  padding: const EdgeInsets.all(16),
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: orderController.isCancelledOrdersLoading.value
                        ? null
                        : () => orderController.fetchCancelledOrders(isLoadMore: true),
                    child: orderController.isCancelledOrdersLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Load More'),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class CancelledOrderCard extends StatelessWidget {
  final CurrentOrder order;

  const CancelledOrderCard({
    Key? key,
    required this.order,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.orderNumber}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'CANCELLED',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(),
            _buildInfoRow(Icons.person, 'Customer', order.client.name),
            _buildInfoRow(Icons.phone, 'Phone', order.client.phone.isNotEmpty ? order.client.phone.first : 'N/A'),
            _buildInfoRow(Icons.home, 'Address', order.client.address),
            _buildInfoRow(Icons.location_city, 'City', order.client.city),
            _buildInfoRow(Icons.payments, 'Total Amount', '\$${order.totalAmount}'),
            _buildInfoRow(Icons.payment, 'Payment Method', order.paymentMethod),
            
            if (order.cancelReason.isNotEmpty)
              _buildInfoRow(Icons.cancel, 'Cancel Reason', order.cancelReason),
            
            const SizedBox(height: 8),
            _buildInfoRow(Icons.access_time, 'Cancelled At', _formatDate(order.updatedAt)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }
}
