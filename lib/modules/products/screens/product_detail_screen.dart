import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/product_model.dart';
import '../controller/product_controller.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product    = Get.arguments as ProductModel;
    final controller = Get.find<ProductController>();
    final cs         = Theme.of(context).colorScheme;
    final tt         = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── App Bar with image carousel ──────────────────────────────
          SliverAppBar(
            expandedHeight: 320,
            pinned:          true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  Hero(
                    tag: 'product_${product.id}',
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount:  product.images.isEmpty ? 1 : product.images.length,
                      itemBuilder: (_, i) {
                        final url = product.images.isEmpty
                            ? product.thumbnail
                            : product.images[i];
                        return CachedNetworkImage(
                          imageUrl:    url,
                          fit:         BoxFit.cover,
                          placeholder: (_, __) => Container(
                              color: cs.surfaceContainerHighest),
                          errorWidget: (_, __, ___) =>
                              Icon(Icons.broken_image_outlined,
                                  size: 64, color: cs.outline),
                        );
                      },
                    ),
                  ),
                  // Page dots
                  if (product.images.length > 1)
                    Positioned(
                      bottom: 12,
                      left: 0, right: 0,
                      child: Center(
                        child: SmoothPageIndicator(
                          controller: _pageController,
                          count:      product.images.length,
                          effect:     ExpandingDotsEffect(
                            dotHeight:     8,
                            dotWidth:      8,
                            activeDotColor: cs.primary,
                            dotColor:      cs.surfaceContainerHighest,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              Obx(() {
                final liked = controller.isWishlisted(product.id);
                return IconButton(
                  icon: Icon(
                    liked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: liked ? Colors.red : null,
                  ),
                  onPressed: () => controller.toggleWishlist(product),
                );
              }),
            ],
          ),

          // ── Content ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Price row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(product.title,
                            style: tt.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: tt.headlineMedium?.copyWith(
                              color:      cs.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (product.discountPercentage > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color:        cs.errorContainer,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '-${product.discountPercentage.toStringAsFixed(0)}${AppStrings.off}',
                                style: TextStyle(
                                  color:      cs.error,
                                  fontSize:   11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Rating + stock
                  Row(
                    children: [
                      _RatingBadge(rating: product.rating),
                      const SizedBox(width: 12),
                      _StatusChip(status: product.availabilityStatus),
                      const SizedBox(width: 8),
                      Text('${product.stock} left',
                          style: tt.bodySmall?.copyWith(color: cs.outline)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Info chips
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: [
                      _InfoChip(
                          icon:  Icons.category_outlined,
                          label: product.category),
                      _InfoChip(
                          icon:  Icons.business_outlined,
                          label: product.brand),
                    ],
                  ),
                  const Divider(height: 32),

                  // Description
                  Text(AppStrings.description,
                      style: tt.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(product.description,
                      style: tt.bodyMedium
                          ?.copyWith(height: 1.6, color: cs.onSurfaceVariant)),

                  // Reviews
                  if (product.reviews.isNotEmpty) ...[
                    const Divider(height: 32),
                    Text(AppStrings.reviews,
                        style: tt.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...product.reviews.map((r) => _ReviewCard(review: r)),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  final double rating;
  const _RatingBadge({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:        Colors.amber.shade50,
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 16, color: Colors.amber.shade600),
          const SizedBox(width: 4),
          Text(rating.toStringAsFixed(1),
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Color bg, fg;
    if (status.toLowerCase().contains('in stock')) {
      bg = Colors.green.shade50; fg = Colors.green.shade700;
    } else if (status.toLowerCase().contains('low')) {
      bg = Colors.orange.shade50; fg = Colors.orange.shade700;
    } else {
      bg = cs.errorContainer; fg = cs.error;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(status,
          style: TextStyle(
              color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String   label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color:        cs.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: cs.onSecondaryContainer),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color:      cs.onSecondaryContainer,
                  fontSize:   12,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin:  const EdgeInsets.only(bottom: 10),
      color:   cs.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: cs.primaryContainer,
                  child: Text(
                    review.reviewerName.isNotEmpty
                        ? review.reviewerName[0].toUpperCase()
                        : '?',
                    style:
                        TextStyle(color: cs.onPrimaryContainer),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(review.reviewerName,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < review.rating.round()
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size:  14,
                      color: Colors.amber.shade600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(review.comment,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: cs.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}