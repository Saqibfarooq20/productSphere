import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../controller/product_controller.dart';
import '../widgets/category_chip.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/product_card.dart';
import '../widgets/shimmer_grid.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName,
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          // Wishlist
          Obx(() => Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: const Icon(Icons.favorite_rounded),
                onPressed: () => Get.toNamed(AppRoutes.wishlist),
              ),
              if (controller.wishlistIds.isNotEmpty)
                Positioned(
                  top: 6, right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color:  Theme.of(context).colorScheme.error,
                      shape:  BoxShape.circle,
                    ),
                    child: Text(
                      '${controller.wishlistIds.length}',
                      style: TextStyle(
                          color:    Theme.of(context).colorScheme.onError,
                          fontSize: 9,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          )),
          // Dark mode toggle
          Obx(() => IconButton(
            icon: Icon(controller.isDarkMode.value
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded),
            onPressed: controller.toggleTheme,
          )),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: controller.refresh,
        child: CustomScrollView(
          controller: controller.scrollController,
          slivers: [
            // ── Search bar ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: CustomSearchBar(
                  onChanged: controller.onSearchChanged,
                  onClear:   controller.clearSearch,
                ),
              ),
            ),

            // ── Category chips ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: Obx(() => SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection:  Axis.horizontal,
                  padding:          const EdgeInsets.symmetric(horizontal: 12),
                  itemCount:        controller.categories.length,
                  itemBuilder: (_, i) {
                    final cat = controller.categories[i];
                    return CategoryChip(
                      label:      cat,
                      isSelected: controller.selectedCategory.value == cat,
                      onTap:      () => controller.selectCategory(cat),
                    );
                  },
                ),
              )),
            ),

            // ── Products ────────────────────────────────────────────────
            Obx(() {
              final state = controller.viewState.value;

              if (state == ViewState.loading) {
                return const SliverFillRemaining(child: ShimmerGrid());
              }

              if (state == ViewState.error) {
                return SliverFillRemaining(
                  child: ErrorView(
                    message: controller.errorMessage.value,
                    onRetry: controller.refresh,
                  ),
                );
              }

              if (state == ViewState.empty) {
                return SliverFillRemaining(
                  child: EmptyView(
                    message: controller.searchQuery.value.isNotEmpty
                        ? AppStrings.emptySearch
                        : AppStrings.emptyProducts,
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.all(AppConstants.gridSpacing),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:   2,
                    crossAxisSpacing: AppConstants.gridSpacing,
                    mainAxisSpacing:  AppConstants.gridSpacing,
                    childAspectRatio: 0.68,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = controller.products[index];
                      return ProductCard(
                        product: product,
                        onTap: () => Get.toNamed(
                          AppRoutes.productDetail,
                          arguments: product,
                        ),
                      );
                    },
                    childCount: controller.products.length,
                  ),
                ),
              );
            }),

            // ── Pagination loader ────────────────────────────────────────
            Obx(() => SliverToBoxAdapter(
              child: controller.hasMore &&
                      controller.viewState.value == ViewState.idle
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : const SizedBox.shrink(),
            )),
          ],
        ),
      ),
    );
  }
}