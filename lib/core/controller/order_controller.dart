import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_app_1/core/models/current_order.dart';
import 'package:test_app_1/core/constraint/const.dart' as api_constants;

class OrderController extends GetxController with WidgetsBindingObserver {
  final RxList<CurrentOrder> currentOrders = <CurrentOrder>[].obs;
  final Rx<CurrentOrder?> startedOrder = Rx<CurrentOrder?>(null);
  final RxBool hasStartedOrder = false.obs;
  final RxList<CurrentOrder> cancelledOrders = <CurrentOrder>[].obs;
  final RxList<CurrentOrder> onHoldOrders = <CurrentOrder>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isCancelledOrdersLoading = false.obs;
  final RxBool isOnHoldOrdersLoading = false.obs;
  final RxInt currentPage = 1.obs;
  final RxInt onHoldCurrentPage = 1.obs;
  final RxBool hasMoreCancelledOrders = true.obs;
  final RxBool hasMoreOnHoldOrders = true.obs;
  final RxString errorMessageOnHold = ''.obs; // Added for error handling

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    fetchCurrentOrders();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint('App resumed, refreshing orders...');
      fetchCurrentOrders();
    }
  }

  Future<void> fetchCurrentOrders() async {
    isLoading.value = true;

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        Get.snackbar(
          'Authentication Error',
          'You are not logged in. Please login to view orders.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        isLoading.value = false;
        return;
      }

      final url = api_constants.baseUrl + api_constants.currentOrders;
      debugPrint('Fetching orders from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        debugPrint('Orders fetched successfully: ${response.body}');

        try {
          final OrderResponse orderResponse = OrderResponse.fromJson(jsonDecode(response.body));

          if (orderResponse.success) {
            currentOrders.value = orderResponse.data.currentOrders;
            hasStartedOrder.value = orderResponse.data.hasStartedOrder;
            if (orderResponse.data.hasStartedOrder && orderResponse.data.startedOrder != null) {
              if (orderResponse.data.startedOrder is Map) {
                startedOrder.value = CurrentOrder.fromJson(orderResponse.data.startedOrder as Map<String, dynamic>);
              } else {
                try {
                  var startedOrderMap = orderResponse.data.startedOrder;
                  if (orderResponse.data.startedOrder is String) {
                    startedOrderMap = jsonDecode(orderResponse.data.startedOrder);
                  }
                  startedOrder.value = CurrentOrder.fromJson(startedOrderMap as Map<String, dynamic>);
                } catch (e) {
                  debugPrint('Error parsing startedOrder: $e');
                  startedOrder.value = null;
                }
              }
            } else {
              startedOrder.value = null;
            }

            if (currentOrders.isEmpty && !hasStartedOrder.value) {
              Get.snackbar(
                'Information',
                'No current orders available',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.blue.withOpacity(0.5),
                colorText: Colors.white,
              );
            }
          } else {
            debugPrint('API request not successful: ${orderResponse.message}');
            Get.snackbar(
              'Error',
              orderResponse.message,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red.withOpacity(0.5),
              colorText: Colors.white,
            );
          }
        } catch (e) {
          debugPrint('Error parsing response: $e');
          Get.snackbar(
            'Error',
            'Invalid response format from server. Please try again later.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withOpacity(0.5),
            colorText: Colors.white,
          );
        }
      } else {
        debugPrint('Failed to fetch orders: ${response.statusCode} - ${response.body}');
        Get.snackbar(
          'Error',
          'Failed to load orders. Status code: ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('Exception during fetch: $e');
      Get.snackbar(
        'Connection Error',
        'Failed to load orders. Please check your connection.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.5),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCancelledOrders({bool isLoadMore = false}) async {
    if (isLoadMore && !hasMoreCancelledOrders.value) return;

    isCancelledOrdersLoading.value = true;

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        Get.snackbar(
          'Authentication Error',
          'You are not logged in. Please login to view cancelled orders.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
        );
        return;
      }

      if (!isLoadMore) {
        currentPage.value = 1;
        cancelledOrders.clear();
      }

      final url = '${api_constants.baseUrl}${api_constants.cancelledOrders}?limit=10&page=${currentPage.value}';
      debugPrint('Fetching cancelled orders from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        debugPrint('Cancelled orders fetched successfully: ${response.body}');

        try {
          final jsonResponse = jsonDecode(response.body);

          if (jsonResponse is Map<String, dynamic> &&
              jsonResponse['success'] == true &&
              jsonResponse['data'] is Map<String, dynamic> &&
              jsonResponse['data']['orders'] is List) {
            final List<dynamic> ordersData = jsonResponse['data']['orders'] ?? [];

            final List<CurrentOrder> newOrders = [];
            for (var orderData in ordersData) {
              if (orderData != null && orderData is Map<String, dynamic>) {
                try {
                  final order = CurrentOrder.fromJson(orderData);
                  newOrders.add(order);
                } catch (e) {
                  debugPrint('Error parsing individual cancelled order: $e');
                  debugPrint('Problematic order data: $orderData');
                }
              } else {
                debugPrint('Skipping null or invalid order data: $orderData');
              }
            }

            if (isLoadMore) {
              cancelledOrders.addAll(newOrders);
            } else {
              cancelledOrders.value = newOrders;
            }

            hasMoreCancelledOrders.value = jsonResponse['data']['hasMore'] ?? false;

            if (newOrders.isNotEmpty) {
              currentPage.value++;
            }

            if (cancelledOrders.isEmpty && !isLoadMore) {
              Get.snackbar(
                'Information',
                'No cancelled orders found',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.blue.withOpacity(0.5),
                colorText: Colors.white,
              );
            }
          } else {
            debugPrint('API request not successful or unexpected format: ${jsonResponse['message']}');
            Get.snackbar(
              'Error',
              jsonResponse['message'] ?? 'Failed to load cancelled orders',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red.withOpacity(0.5),
              colorText: Colors.white,
            );
          }
        } catch (e) {
          debugPrint('Error parsing cancelled orders response: $e');
          Get.snackbar(
            'Error',
            'Invalid response format from server. Please contact support.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withOpacity(0.5),
            colorText: Colors.white,
          );
        }
      } else {
        debugPrint('Failed to fetch cancelled orders: ${response.statusCode} - ${response.body}');
        Get.snackbar(
          'Error',
          'Failed to load cancelled orders. Status code: ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('Exception during fetch cancelled orders: $e');
      Get.snackbar(
        'Connection Error',
        'Failed to load cancelled orders. Please check your connection.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.5),
        colorText: Colors.white,
      );
    } finally {
      isCancelledOrdersLoading.value = false;
    }
  }

  Future<void> fetchOnHoldOrders({bool isLoadMore = false}) async {
    if (isLoadMore && !hasMoreOnHoldOrders.value) return;

    isOnHoldOrdersLoading.value = true;
    errorMessageOnHold.value = ''; // Clear previous error

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        errorMessageOnHold.value = 'You are not logged in. Please login to view on-hold orders.';
        Get.snackbar(
          'Authentication Error',
          errorMessageOnHold.value,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
        );
        return;
      }

      if (!isLoadMore) {
        onHoldCurrentPage.value = 1;
        onHoldOrders.clear();
      }

      final url = '${api_constants.baseUrl}${api_constants.onHoldOrders}?limit=10&page=${onHoldCurrentPage.value}';
      debugPrint('Fetching on-hold orders from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        debugPrint('On-hold orders fetched successfully: ${response.body}');

        try {
          final jsonResponse = jsonDecode(response.body);

          if (jsonResponse is Map<String, dynamic> &&
              jsonResponse['success'] == true &&
              jsonResponse['data'] is Map<String, dynamic> &&
              jsonResponse['data']['orders'] is List) {
            final List<dynamic> ordersData = jsonResponse['data']['orders'] ?? [];

            final List<CurrentOrder> newOrders = [];
            for (var orderData in ordersData) {
              if (orderData != null && orderData is Map<String, dynamic>) {
                try {
                  final order = CurrentOrder.fromJson(orderData);
                  newOrders.add(order);
                } catch (e) {
                  debugPrint('Error parsing individual on-hold order: $e');
                  debugPrint('Problematic order data: $orderData');
                }
              } else {
                debugPrint('Skipping null or invalid order data: $orderData');
              }
            }

            if (isLoadMore) {
              onHoldOrders.addAll(newOrders);
            } else {
              onHoldOrders.value = newOrders;
            }

            hasMoreOnHoldOrders.value = jsonResponse['data']['hasMore'] ?? false;

            if (newOrders.isNotEmpty) {
              onHoldCurrentPage.value++;
            }

            if (onHoldOrders.isEmpty && !isLoadMore) {
              errorMessageOnHold.value = 'No on-hold orders found';
              Get.snackbar(
                'Information',
                errorMessageOnHold.value,
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.blue.withOpacity(0.5),
                colorText: Colors.white,
              );
            }
          } else {
            errorMessageOnHold.value = jsonResponse['message'] ?? 'Failed to load on-hold orders';
            debugPrint('API request not successful or unexpected format: ${jsonResponse['message']}');
            Get.snackbar(
              'Error',
              errorMessageOnHold.value,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red.withOpacity(0.5),
              colorText: Colors.white,
            );
          }
        } catch (e) {
          errorMessageOnHold.value = 'Invalid response format from server. Please contact support.';
          debugPrint('Error parsing on-hold orders response: $e');
          Get.snackbar(
            'Error',
            errorMessageOnHold.value,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withOpacity(0.5),
            colorText: Colors.white,
          );
        }
      } else {
        try {
          final jsonResponse = jsonDecode(response.body);
          errorMessageOnHold.value = jsonResponse['message'] ?? 'Failed to load on-hold orders. Status code: ${response.statusCode}';
          if (jsonResponse['message'].contains('Cast to ObjectId failed')) {
            errorMessageOnHold.value = 'Invalid order ID format. Please try again.';
          }
        } catch (e) {
          errorMessageOnHold.value = 'Failed to load on-hold orders. Status code: ${response.statusCode}';
        }
        debugPrint('Failed to fetch on-hold orders: ${response.statusCode} - ${response.body}');
        Get.snackbar(
          'Error',
          errorMessageOnHold.value,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      errorMessageOnHold.value = 'Failed to load on-hold orders. Please check your connection.';
      debugPrint('Exception during fetch on-hold orders: $e');
      Get.snackbar(
        'Connection Error',
        errorMessageOnHold.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.5),
        colorText: Colors.white,
      );
    } finally {
      isOnHoldOrdersLoading.value = false;
    }
  }

  Future<void> startOrder(String orderId) async {
    if (!isValidObjectId(orderId)) {
      Get.snackbar(
        'Error',
        'Invalid order ID format',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.5),
        colorText: Colors.white,
      );
      return;
    }

    try {
      if (hasStartedOrder.value && startedOrder.value != null) {
        if (startedOrder.value!.id != orderId) {
          Get.snackbar(
            'Cannot Start Order',
            'You already have an active delivery. Please complete your current order first.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange.withOpacity(0.8),
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );
          return;
        }
      }

      SharedPreferences prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        Get.snackbar(
          'Authentication Error',
          'You are not logged in. Please login to start an order.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
        );
        return;
      }

      isLoading.value = true;

      final statusUrl = '${api_constants.baseUrl}${api_constants.updateOrderStatus}$orderId/status';
      debugPrint('Starting order at: $statusUrl');

      final Map<String, dynamic> statusPayload = {
        "status": "Order Started",
        "cancelReason": "",
        "location": "Dummy location",
        "duration": "Dummy duration"
      };

      final statusResponse = await http.patch(
        Uri.parse(statusUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(statusPayload),
      ).timeout(const Duration(seconds: 15));

      if (statusResponse.statusCode == 200) {
        debugPrint('Order started successfully: ${statusResponse.body}');
        await fetchCurrentOrders();
        Get.snackbar(
          'Success',
          'Order #$orderId started successfully',
          backgroundColor: Colors.green.withOpacity(0.5),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        debugPrint('Failed to start order: ${statusResponse.statusCode} - ${statusResponse.body}');
        String errorMessage = 'Failed to start order. Status code: ${statusResponse.statusCode}';
        try {
          final jsonResponse = jsonDecode(statusResponse.body);
          if (jsonResponse['message'].contains('Cast to ObjectId failed')) {
            errorMessage = 'Invalid order ID format. Please try again.';
          } else {
            errorMessage = jsonResponse['message'] ?? errorMessage;
          }
        } catch (e) {
          // Non-JSON response
        }
        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('Exception during start order: $e');
      Get.snackbar(
        'Error',
        'Failed to start order: ${e.toString().split('\n').first}',
        backgroundColor: Colors.red.withOpacity(0.5),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> cancelOrder(String orderId, {String cancelReason = "User cancelled"}) async {
    if (!isValidObjectId(orderId)) {
      Get.snackbar(
        'Error',
        'Invalid order ID format',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.5),
        colorText: Colors.white,
      );
      return;
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        Get.snackbar(
          'Authentication Error',
          'You are not logged in. Please login to cancel an order.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
        );
        return;
      }

      isLoading.value = true;

      final url = '${api_constants.baseUrl}${api_constants.updateOrderStatus}$orderId/status';
      debugPrint('Cancelling order at: $url');

      final Map<String, dynamic> cancelPayload = {
        "status": "Cancelled",
        "cancelReason": cancelReason,
        "location": "",
        "duration": ""
      };

      final response = await http.patch(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(cancelPayload),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        debugPrint('Order cancelled successfully: ${response.body}');
        await fetchCurrentOrders();
        await fetchOnHoldOrders(); // Refresh on-hold orders
        Get.snackbar(
          'Success',
          'Order #$orderId cancelled successfully',
          backgroundColor: Colors.green.withOpacity(0.5),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        debugPrint('Failed to cancel order: ${response.statusCode} - ${response.body}');
        String errorMessage = 'Failed to cancel order. Status code: ${response.statusCode}';
        try {
          final jsonResponse = jsonDecode(response.body);
          if (jsonResponse['message'].contains('Cast to ObjectId failed')) {
            errorMessage = 'Invalid order ID format. Please try again.';
          } else {
            errorMessage = jsonResponse['message'] ?? errorMessage;
          }
        } catch (e) {
          // Non-JSON response
        }
        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('Exception during cancel order: $e');
      Get.snackbar(
        'Error',
        'Failed to cancel order: ${e.toString().split('\n').first}',
        backgroundColor: Colors.red.withOpacity(0.5),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> completeOrder(String orderId) async {
    if (!isValidObjectId(orderId)) {
      Get.snackbar(
        'Error',
        'Invalid order ID format',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.5),
        colorText: Colors.white,
      );
      return;
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        Get.snackbar(
          'Authentication Error',
          'You are not logged in. Please login to complete an order.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
        );
        return;
      }

      isLoading.value = true;

      final url = api_constants.baseUrl + api_constants.completeOrder + orderId;
      debugPrint('Completing order at: $url');

      final response = await http.patch(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        if (jsonResponse['success'] == true) {
          await fetchCurrentOrders();
          Get.snackbar(
            'Success',
            'Order #$orderId completed successfully',
            backgroundColor: Colors.green.withOpacity(0.5),
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          debugPrint('Failed to complete order: ${jsonResponse['message']}');
          Get.snackbar(
            'Error',
            jsonResponse['message'] ?? 'Failed to complete order. Please try again.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withOpacity(0.5),
            colorText: Colors.white,
          );
        }
      } else {
        debugPrint('Failed to complete order: ${response.statusCode} - ${response.body}');
        String errorMessage = 'Failed to complete order. Status code: ${response.statusCode}';
        try {
          final jsonResponse = jsonDecode(response.body);
          if (jsonResponse['message'].contains('Cast to ObjectId failed')) {
            errorMessage = 'Invalid order ID format. Please try again.';
          } else {
            errorMessage = jsonResponse['message'] ?? errorMessage;
          }
        } catch (e) {
          // Non-JSON response
        }
        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.5),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('Exception during complete order: $e');
      Get.snackbar(
        'Error',
        'Failed to complete order: ${e.toString().split('\n').first}',
        backgroundColor: Colors.red.withOpacity(0.5),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  bool isValidObjectId(String id) {
    return RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(id);
  }
}