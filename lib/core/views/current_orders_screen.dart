import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app_1/core/controller/order_controller.dart';
import 'package:test_app_1/core/views/started_order_view.dart';
import 'package:test_app_1/core/models/current_order.dart';

class CurrentOrdersScreen extends StatelessWidget {
  const CurrentOrdersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final OrderController orderController = Get.find<OrderController>();

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Current Orders'),
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.refresh),
      //       onPressed: () {
      //         orderController.fetchCurrentOrders();
      //       },
      //     ),
      //   ],
      // ),
      body: Obx(() {
        // Show loading indicator
        if (orderController.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Check if there's a started order - show both started order banner AND current orders
        return RefreshIndicator(
          onRefresh: () => orderController.fetchCurrentOrders(),
          child: CustomScrollView(
            slivers: [
              // Show started order banner if exists
              if (orderController.hasStartedOrder.value && orderController.startedOrder.value != null)
                SliverToBoxAdapter(
                  child: StartedOrderBanner(order: orderController.startedOrder.value!),
                ),
              
              // Show current orders section header if there are orders
              if (orderController.currentOrders.isNotEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Text(
                      'Available Orders',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              
              // Show current orders list or empty state
              if (orderController.currentOrders.isEmpty && !orderController.hasStartedOrder.value)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.inbox_outlined,
                          size: 80,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No current orders available',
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
                            orderController.fetchCurrentOrders();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Refresh'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (orderController.currentOrders.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.all(8),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final order = orderController.currentOrders[index];
                        return OrderCard(order: order, orderController: orderController);
                      },
                      childCount: orderController.currentOrders.length,
                    ),
                  ),
                )
              else if (orderController.hasStartedOrder.value && orderController.currentOrders.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No new orders available',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Complete your current delivery to accept new orders',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      }));
    }
  }

class OrderCard extends StatelessWidget {
  final CurrentOrder order;
  final OrderController orderController;

  const OrderCard({
    Key? key,
    required this.order,
    required this.orderController,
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
                    color: _getStatusColor(order.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order.status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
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
            _buildInfoRow(Icons.timer, 'Duration', order.duration),
            _buildInfoRow(Icons.payments, 'Payment', '${order.paymentMethod} - \$${order.totalAmount}'),
            
            if (order.notes.isNotEmpty)
              _buildInfoRow(Icons.note, 'Notes', order.notes),
            
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: Obx(() {
                    // Check if user already has a started order
                    bool hasStartedOrder = orderController.hasStartedOrder.value;
                    bool isCurrentOrderStarted = hasStartedOrder && 
                        orderController.startedOrder.value?.id == order.id;
                    
                    return ElevatedButton.icon(
                      onPressed: hasStartedOrder && !isCurrentOrderStarted ? null : () {
                        orderController.startOrder(order.id);
                      },
                      icon: Icon(
                        hasStartedOrder && !isCurrentOrderStarted 
                            ? Icons.block 
                            : Icons.play_arrow,
                      ),
                      label: Text(
                        hasStartedOrder && !isCurrentOrderStarted 
                            ? 'Busy' 
                            : 'Start',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasStartedOrder && !isCurrentOrderStarted 
                            ? Colors.grey 
                            : Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    );
                  }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showCancelDialog(context, order.id, orderController);
                    },
                    icon: const Icon(Icons.cancel),
                    label: const Text('Cancel'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.blue;
      case 'in-progress':
      case 'in progress':
      case 'order started':
        return Colors.indigo;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showCancelDialog(BuildContext context, String orderId, OrderController orderController) {
    final TextEditingController reasonController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cancel Order'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Are you sure you want to cancel this order?'),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(
                  labelText: 'Reason for cancellation (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                final reason = reasonController.text.trim();
                orderController.cancelOrder(
                  orderId, 
                  cancelReason: reason.isEmpty ? "User cancelled" : reason,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Yes, Cancel'),
            ),
          ],
        );
      },
    );
  }
}

class StartedOrderWidget extends StatelessWidget {
  final CurrentOrder order;

  const StartedOrderWidget({Key? key, required this.order}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isOrderStarted = order.status.toLowerCase() == 'order started';

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: isOrderStarted ? Colors.indigo.withOpacity(0.1) : Colors.green.withOpacity(0.1),
          child: Column(
            children: [
              Icon(
                isOrderStarted ? Icons.directions_bike : Icons.delivery_dining, 
                size: 48, 
                color: isOrderStarted ? Colors.indigo : Colors.green
              ),
              const SizedBox(height: 8),
              Text(
                isOrderStarted 
                    ? 'You are delivering order #${order.orderNumber}'
                    : 'Active delivery: Order #${order.orderNumber}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Status: ${order.status}',
                style: TextStyle(
                  fontSize: 16,
                  color: isOrderStarted ? Colors.indigo : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Get.to(() => StartedOrderView(order: order));
                },
                icon: const Icon(Icons.arrow_forward),
                label: const Text('View Order Details'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isOrderStarted ? Colors.indigo : Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.info_outline,
                  size: 48,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'You cannot accept new orders until you complete or cancel the current delivery.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// New banner component for started orders that doesn't take full screen
class StartedOrderBanner extends StatelessWidget {
  final CurrentOrder order;

  const StartedOrderBanner({Key? key, required this.order}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isOrderStarted = order.status.toLowerCase() == 'order started';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isOrderStarted ? Colors.indigo.withOpacity(0.1) : Colors.green.withOpacity(0.1),
        border: Border.all(
          color: isOrderStarted ? Colors.indigo : Colors.green,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  isOrderStarted ? Icons.directions_bike : Icons.delivery_dining,
                  size: 32,
                  color: isOrderStarted ? Colors.indigo : Colors.green,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOrderStarted
                            ? 'Currently Delivering'
                            : 'Active Delivery',
                        style: TextStyle(
                          fontSize: 14,
                          color: isOrderStarted ? Colors.indigo : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Order #${order.orderNumber}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Status: ${order.status}',
                        style: const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Get.to(() => StartedOrderView(order: order));
                },
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('View Details'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isOrderStarted ? Colors.indigo : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
