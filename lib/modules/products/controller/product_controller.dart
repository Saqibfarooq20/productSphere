import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/debouncer.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/product_service.dart';
import '../../../data/services/wishlist_service.dart';

enum ViewState { idle, loading, loadingMore, error, empty }

class ProductController extends GetxController {
  final ProductService  _productService;
  final WishlistService _wishlistService;

  ProductController({
    required ProductService  productService,
    required WishlistService wishlistService,
  })  : _productService  = productService,
        _wishlistService = wishlistService;

  // ── Observables ──────────────────────────────────────────────────────────
  final products         = <ProductModel>[].obs;
  final categories       = <String>[AppConstants.filterAll].obs;
  final wishlistIds      = <int>{}.obs;
  final viewState        = ViewState.idle.obs;
  final selectedCategory = AppConstants.filterAll.obs;
  final searchQuery      = ''.obs;
  final isDarkMode       = false.obs;
  final errorMessage     = ''.obs;

  // ── Pagination ────────────────────────────────────────────────────────────
  int  _skip           = 0;
  bool _hasMore        = true;
  bool _isFetchingMore = false;

  // ── Scroll ────────────────────────────────────────────────────────────────
  final scrollController = ScrollController();

  // ── Debouncer ─────────────────────────────────────────────────────────────
  final _debouncer = Debouncer(milliseconds: AppConstants.debounceMs);

  // ── Lifecycle ─────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    _loadWishlist();
    _loadCategories();
    loadProducts(refresh: true);
    scrollController.addListener(_onScroll);
  }

  @override
  void onClose() {
    scrollController.dispose();
    _debouncer.dispose();
    super.onClose();
  }

  // ── Theme ─────────────────────────────────────────────────────────────────
  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    Get.changeThemeMode(
        isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  // ── Wishlist ──────────────────────────────────────────────────────────────
  Future<void> _loadWishlist() async {
    final ids = await _wishlistService.loadWishlist();
    wishlistIds.addAll(ids);
  }

  void toggleWishlist(ProductModel product) {
    if (wishlistIds.contains(product.id)) {
      wishlistIds.remove(product.id);
      Get.snackbar(
        AppStrings.wishlist, AppStrings.removedFromWishlist,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } else {
      wishlistIds.add(product.id);
      Get.snackbar(
        AppStrings.wishlist, AppStrings.addedToWishlist,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        backgroundColor: Get.theme.colorScheme.primaryContainer,
      );
    }
    _wishlistService.saveWishlist(wishlistIds.toSet());
  }

  bool isWishlisted(int id) => wishlistIds.contains(id);

  List<ProductModel> get wishlistProducts =>
      products.where((p) => wishlistIds.contains(p.id)).toList();

  // ── Categories ────────────────────────────────────────────────────────────
  Future<void> _loadCategories() async {
    try {
      final cats = await _productService.getCategories();
      if (cats.isNotEmpty) {
        categories.assignAll([AppConstants.filterAll, ...cats]);
      }
    } catch (_) {
      // Will be extracted from products after first load
    }
  }

  void _extractCategoriesFromProducts() {
    final existing = categories.toSet();
    final fromProducts = products.map((p) => p.category)
        .where((c) => c.isNotEmpty && !existing.contains(c))
        .toSet()
        .toList()
      ..sort();
    if (fromProducts.isNotEmpty) {
      categories.addAll(fromProducts);
    }
  }

  // ── Products ──────────────────────────────────────────────────────────────
  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      _skip    = 0;
      _hasMore = true;
      products.clear();
      viewState.value = ViewState.loading;
    }

    if (!_hasMore || _isFetchingMore) return;
    _isFetchingMore = true;

    try {
      final isSearching = searchQuery.value.isNotEmpty;
      final isCatFilter = selectedCategory.value != AppConstants.filterAll;

      final response = isCatFilter
          ? await _productService.getByCategory(
              selectedCategory.value, skip: _skip)
          : isSearching
              ? await _productService.searchProducts(
                  searchQuery.value, skip: _skip)
              : await _productService.getProducts(skip: _skip);

      if (refresh) products.clear();
      products.addAll(response.products);
      _skip   += response.products.length;
      _hasMore = response.hasMore;

      _extractCategoriesFromProducts();

      viewState.value =
          products.isEmpty ? ViewState.empty : ViewState.idle;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      if (products.isEmpty) viewState.value = ViewState.error;
    } catch (_) {
      errorMessage.value = AppStrings.apiError;
      if (products.isEmpty) viewState.value = ViewState.error;
    } finally {
      _isFetchingMore = false;
    }
  }

  Future<void> refresh() => loadProducts(refresh: true);

  bool get hasMore        => _hasMore;
  bool get isFetchingMore => _isFetchingMore;

  // ── Search ────────────────────────────────────────────────────────────────
  void onSearchChanged(String query) {
    _debouncer.run(() {
      searchQuery.value = query.trim();
      loadProducts(refresh: true);
    });
  }

  void clearSearch() {
    searchQuery.value = '';
    loadProducts(refresh: true);
  }

  // ── Category Filter ───────────────────────────────────────────────────────
  void selectCategory(String cat) {
    if (selectedCategory.value == cat) return;
    selectedCategory.value = cat;
    searchQuery.value      = '';
    loadProducts(refresh: true);
  }

  // ── Infinite Scroll ───────────────────────────────────────────────────────
  void _onScroll() {
    final pos = scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent * AppConstants.scrollThreshold) {
      loadProducts();
    }
  }
}
