import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/themes/app_theme.dart';
import 'core/constants/app_strings.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProductSphereApp());
}

class ProductSphereApp extends StatelessWidget {
  const ProductSphereApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title:          AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme:          AppTheme.light,
      darkTheme:      AppTheme.dark,
      themeMode:      ThemeMode.system,
      initialRoute:   AppRoutes.productList,
      getPages:       AppPages.routes,
    );
  }
}