import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashService {
  Future<void> navigateToNextScreen() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    debugPrint('SplashService: Token found: $token');
    if (token != null) {
      // If the user is already logged in, navigate to the main screen
      Get.offNamed('/main');
    } else {
      // If not logged in, navigate to the login screen
      Get.offNamed('/login');
    }
  }
}