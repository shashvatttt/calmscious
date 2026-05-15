import 'package:calmscious/res/routes/routes_name.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'res/routes/routes.dart';
import 'data/network/api_provider.dart';
import 'view_model/cart_controller.dart';
import 'view_model/checkout_controller.dart';

void main() async {
  await GetStorage.init();
  Get.put(ApiProvider());
  Get.put(CartController(), permanent: true);
  Get.put(CheckoutController(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Calmscious',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.cyan),
        useMaterial3: true,
      ),
      initialRoute: RouteName.splashScreen,
      getPages: AppRoutes.appRoutes(),
    );
  }
}
