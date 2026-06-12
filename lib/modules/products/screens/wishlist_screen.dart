import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../controller/product_controller.dart';
import '../widgets/empty_view.dart';
import '../widgets/product_card.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.wishlist,
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Obx(() {
        final items = controller.wishlistProducts;
        if (items.isEmpty) {
          return const EmptyView(message: 'Your wishlist is empty');
        }
        return GridView.builder(
          padding: const EdgeInsets.all(AppConstants.gridSpacing),
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount:   2,
            crossAxisSpacing: AppConstants.gridSpacing,
            mainAxisSpacing:  AppConstants.gridSpacing,
            childAspectRatio: 0.68,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => ProductCard(
            product: items[i],
            onTap: () => Get.toNamed(
              AppRoutes.productDetail,
              arguments: items[i],
            ),
          ),
        );
      }),
    );
  }
}