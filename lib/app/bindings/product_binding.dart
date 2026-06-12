import 'package:get/get.dart';
import '../../data/services/product_service.dart';
import '../../data/services/wishlist_service.dart';
import '../../modules/products/controller/product_controller.dart';

class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductController>(
      () => ProductController(
        productService: ProductService.instance,
        wishlistService: WishlistService.instance,
      ),
    );
  }
}