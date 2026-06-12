import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

/// Persists wishlist product IDs to local storage.
class WishlistService {
  WishlistService._();
  static final WishlistService instance = WishlistService._();

  Future<Set<int>> loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final ids   = prefs.getStringList(AppConstants.wishlistKey) ?? [];
    return ids.map(int.parse).toSet();
  }

  Future<void> saveWishlist(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      AppConstants.wishlistKey,
      ids.map((e) => e.toString()).toList(),
    );
  }
}