import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app_1/core/models/current_order.dart';
import 'package:test_app_1/core/controller/order_controller.dart';

class StartedOrderView extends StatefulWidget {
  final CurrentOrder order;

  const StartedOrderView({Key? key, required this.order}) : super(key: key);

  @override
  State<StartedOrderView> createState() => _StartedOrderViewState();
}

class _StartedOrderViewState extends State<StartedOrderView> {
  bool isPickedUp = false;
  bool isDelivered = false;
  final OrderController orderController = Get.find<OrderController>();

  @override
  void initState() {
    super.initState();
    // Initialize the checkbox states based on the current order status
    if (widget.order.status == 'PICKED_UP') {
      isPickedUp = true;
    } else if (widget.order.status == 'DELIVERED') {
      isPickedUp = true;
      isDelivered = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${widget.order.orderNumber}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    Text('Order Number: ${widget.order.orderNumber}'),
                    const SizedBox(height: 8),
                    Text('Customer: ${widget.order.client.name}'),
                    const SizedBox(height: 8),
                    Text('Phone: ${widget.order.client.phone.isNotEmpty ? widget.order.client.phone.first : "N/A"}'),
                    const SizedBox(height: 8),
                    Text('Address: ${widget.order.client.address}'),
                    const SizedBox(height: 8),
                    Text('City: ${widget.order.client.city}'),
                    const SizedBox(height: 8),
                    Text('Floor: ${widget.order.client.floor}'),
                    const SizedBox(height: 8),
                    Text('Neighborhood: ${widget.order.client.neighborhood}'),
                    const SizedBox(height: 8),
                    Text('Payment Method: ${widget.order.paymentMethod}'),
                    const SizedBox(height: 8),
                    Text('Total Amount: \$${widget.order.totalAmount}'),
                    const SizedBox(height: 8),
                    Text('Status: ${widget.order.status}'),
                    const SizedBox(height: 8),
                    if (widget.order.notes.isNotEmpty) 
                      Text('Notes: ${widget.order.notes}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Products',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.order.products.length,
                      itemBuilder: (context, index) {
                        final product = widget.order.products[index];
                        return ListTile(
                          title: Text(product.product.name),
                          subtitle: Text('SKU: ${product.product.sku}'),
                          trailing: Text('${product.quantity} x \$${product.price}'),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Delivery Progress',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    CheckboxListTile(
                      title: const Text('Arrived at Pickup Location'),
                      value: isPickedUp || widget.order.status == 'PICKED_UP' || widget.order.status == 'DELIVERED',
                      onChanged: widget.order.status != 'PICKED_UP' && widget.order.status != 'DELIVERED'
                          ? (value) async {
                              if (value == true) {
                                // Call API to update status to PICKED_UP
                                setState(() {
                                  isPickedUp = true;
                                });
                                // In a real app, we would have a method in the OrderController to update the status
                                Get.snackbar(
                                  'Status Updated', 
                                  'Order marked as picked up',
                                  backgroundColor: Colors.green,
                                  colorText: Colors.white,
                                );
                              }
                            }
                          : null,
                    ),
                    CheckboxListTile(
                      title: const Text('Delivered to Customer'),
                      value: isDelivered || widget.order.status == 'DELIVERED',
                      onChanged: (isPickedUp || widget.order.status == 'PICKED_UP') && widget.order.status != 'DELIVERED'
                          ? (value) async {
                              if (value == true) {
                                // Call API to update status to DELIVERED
                                setState(() {
                                  isDelivered = true;
                                });
                                // In a real app, we would have a method in the OrderController to update the status
                                Get.snackbar(
                                  'Status Updated', 
                                  'Order marked as delivered',
                                  backgroundColor: Colors.green,
                                  colorText: Colors.white,
                                );
                              }
                            }
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: (isDelivered || widget.order.status == 'DELIVERED')
                  ? () async {
                      // Complete the order
                      try {
                        await orderController.completeOrder(widget.order.orderNumber);
                        Get.back();
                        Get.snackbar(
                          'Success',
                          'Order completed successfully',
                          backgroundColor: Colors.green,
                          colorText: Colors.white,
                        );
                      } catch (e) {
                        Get.snackbar(
                          'Error',
                          'Failed to complete order: ${e.toString()}',
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Complete Order'),
            ),
          ],
        ),
      ),
    );
  }
}
