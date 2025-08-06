import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_app_1/core/constraint/const.dart';

class AuthController extends GetxController {
  // Define your authentication methods here
  Future<void> login(String email, String password) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final response = await http.post(
        Uri.parse('$baseUrl$logins'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password, "requestFrom": "mobile"}),
      ).timeout(const Duration(seconds: 15)); // Increased timeout
debugPrint('Login response status: ${response.statusCode}');
      if (response.statusCode == 201) {
        var jsonResponse = jsonDecode(response.body);
        if (jsonResponse['data'] != null && jsonResponse['data']['accessToken'] != null) {
          prefs.setString('token', jsonResponse['data']['accessToken']);
          // Handle successful login
          Get.snackbar(
            'Success', 
            'Login successful',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.withOpacity(0.5),
          );
          Get.offNamed('/main');
        } else {
          debugPrint('Login response missing token: ${response.body}');
          Get.snackbar('Login Error', 'Authentication failed. Invalid response from server.');
        }
      } else {
        debugPrint('Login failed: ${response.body}');
        Get.snackbar('Login Error', 'Failed to login. Please check your credentials.');
        // Handle login error
      }
    } catch (e) {
      debugPrint('Exception during login: $e');
      
      String errorMessage = 'Connection failed. ';
      if (e.toString().contains('SocketException') || e.toString().contains('Network is unreachable')) {
        errorMessage += 'Please check your internet connection and make sure the server is accessible.';
      } else if (e.toString().contains('timeout')) {
        errorMessage += 'The request timed out. The server might be down or slow.';
      } else {
        errorMessage += 'An unexpected error occurred.';
      }
      
      Get.snackbar(
        'Connection Error', 
        errorMessage,
        duration: const Duration(seconds: 5),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }


}
