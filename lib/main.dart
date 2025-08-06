import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app_1/core/controller/auth_controller.dart';
import 'package:test_app_1/core/controller/order_controller.dart';
import 'package:test_app_1/core/views/login.dart';
import 'package:test_app_1/core/views/main_page.dart';
import 'package:test_app_1/core/views/splash_screen.dart';

void main(){
  runApp(
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Initialize controllers
  void _initControllers() {
    Get.put(AuthController());
    Get.put(OrderController());
  }

  @override
  Widget build(BuildContext context) {
    // Initialize controllers
    _initControllers();
    
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Delivery Rider App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const SplashScreen()),
        GetPage(name: '/login', page: () => const LoginView()),
        GetPage(name: '/main', page: () => const MainPage()),
      ],
    );
  }
}