import 'package:get/get.dart';
import '../bindings/product_binding.dart';
import '../../modules/products/screens/product_list_screen.dart';
import '../../modules/products/screens/product_detail_screen.dart';
import '../../modules/products/screens/wishlist_screen.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final routes = [
    GetPage(
      name:    AppRoutes.productList,
      page:    () => const ProductListScreen(),
      binding: ProductBinding(),
    ),
    GetPage(
      name:    AppRoutes.productDetail,
      page:    () => const ProductDetailScreen(),
    ),
    GetPage(
      name:    AppRoutes.wishlist,
      page:    () => const WishlistScreen(),
    ),
  ];
}