import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app_1/core/controller/order_controller.dart';
import 'package:test_app_1/core/models/current_order.dart';

class OnHoldOrdersScreen extends StatefulWidget {
  const OnHoldOrdersScreen({Key? key}) : super(key: key);

  @override
  State<OnHoldOrdersScreen> createState() => _OnHoldOrdersScreenState();
}

class _OnHoldOrdersScreenState extends State<OnHoldOrdersScreen> {
  final OrderController orderController = Get.find<OrderController>();

  @override
  void initState() {
    super.initState();
    // Fetch on-hold orders when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      orderController.fetchOnHoldOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Show loading indicator when fetching and no orders are loaded
      if (orderController.isOnHoldOrdersLoading.value &&
          orderController.onHoldOrders.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo),
              ),
              SizedBox(height: 16),
              Text(
                'Loading on-hold orders...',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        );
      }

      // Show error message if there's an error
      if (orderController.errorMessageOnHold.value.isNotEmpty) {
        return RefreshIndicator(
          onRefresh: () => orderController.fetchOnHoldOrders(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 80,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      // Text(
                      //   orderController.errorMessage.value,
                      //   style: const TextStyle(
                      //     fontSize: 20,
                      //     fontWeight: FontWeight.bold,
                      //     color: Colors.grey,
                      //   ),
                      //   textAlign: TextAlign.center,
                      // ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          orderController.fetchOnHoldOrders();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }

      // Show empty state if no orders
      if (orderController.onHoldOrders.isEmpty) {
        return RefreshIndicator(
          onRefresh: () => orderController.fetchOnHoldOrders(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.pause_circle_outline,
                        size: 80,
                        color: Colors.indigo,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No on-hold orders',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Orders on hold will appear here',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          orderController.fetchOnHoldOrders();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }

      // Show orders list
      return RefreshIndicator(
        onRefresh: () => orderController.fetchOnHoldOrders(),
        child: Column(
          children: [
            // Header with count
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                border: Border(
                  bottom: BorderSide(color: Colors.indigo.shade200),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.pause_circle_filled,
                    color: Colors.indigo,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'On-Hold Orders (${orderController.onHoldOrders.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                ],
              ),
            ),
            // Orders list
            Expanded(
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(8),
                itemCount: orderController.onHoldOrders.length +
                    (orderController.hasMoreOnHoldOrders.value ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == orderController.onHoldOrders.length &&
                      orderController.hasMoreOnHoldOrders.value) {
                    // Load more button
                    return Container(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: orderController.isOnHoldOrdersLoading.value
                            ? const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo),
                              )
                            : ElevatedButton.icon(
                                onPressed: () {
                                  orderController.fetchOnHoldOrders(isLoadMore: true);
                                },
                                icon: const Icon(Icons.expand_more),
                                label: const Text('Load More'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.indigo,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                      ),
                    );
                  }

                  final order = orderController.onHoldOrders[index];
                  return OnHoldOrderCard(
                    order: order,
                    orderController: orderController,
                  );
                },
              ),
            ),
          ],
        ),
      );
    });
  }
}

class OnHoldOrderCard extends StatelessWidget {
  final CurrentOrder order;
  final OrderController orderController;

  const OnHoldOrderCard({
    Key? key,
    required this.order,
    required this.orderController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.indigo.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with order number and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.indigo.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.pause_circle_filled,
                          color: Colors.indigo,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order #${order.orderNumber}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'On Hold',
                              style: TextStyle(
                                color: Colors.indigo.shade700,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.indigo,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '\$${order.totalAmount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Customer information
            _buildInfoRow(Icons.person, 'Customer', order.client.name ?? 'N/A'),
            _buildInfoRow(Icons.phone, 'Phone',
                order.client.phone.isNotEmpty ? order.client.phone.first : 'N/A'),
            _buildInfoRow(Icons.location_on, 'Address', order.client.address ?? 'N/A'),
            _buildInfoRow(Icons.location_city, 'City', order.client.city ?? 'N/A'),
            _buildInfoRow(Icons.access_time, 'Duration', order.duration ?? 'N/A'),
            _buildInfoRow(Icons.payment, 'Payment', order.paymentMethod ?? 'N/A'),
            if (order.notes?.isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.indigo.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.note, color: Colors.indigo.shade700, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Notes:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.indigo.shade700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.notes!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: Obx(() {
                    bool hasStartedOrder = orderController.hasStartedOrder.value;
                    return ElevatedButton.icon(
                      onPressed: hasStartedOrder
                          ? null
                          : () {
                              if (isValidObjectId(order.id)) {
                                orderController.startOrder(order.id);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Invalid order ID format'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                      icon: Icon(hasStartedOrder ? Icons.block : Icons.play_arrow),
                      label: Text(hasStartedOrder ? 'Busy' : 'Resume'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasStartedOrder ? Colors.grey : Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (isValidObjectId(order.id)) {
                        _showCancelDialog(context, order.id, orderController);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Invalid order ID format'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.cancel),
                    label: const Text('Cancel'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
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

  // Validate ObjectId to prevent casting errors
  bool isValidObjectId(String id) {
    return RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(id);
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.indigo.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14, color: Colors.black87),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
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
            const Text('Are you sure you want to cancel this on-hold order?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Cancellation Reason (Optional)',
                border: OutlineInputBorder(),
                hintText: 'Enter reason for cancellation',
              ),
              maxLines: 2,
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
              String reason = reasonController.text.trim().isEmpty
                  ? 'Cancelled from on-hold orders'
                  : reasonController.text.trim();
              orderController.cancelOrder(orderId, cancelReason: reason);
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