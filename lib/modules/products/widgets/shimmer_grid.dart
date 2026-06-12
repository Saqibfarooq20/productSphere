import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/constants/app_constants.dart';

class ShimmerGrid extends StatelessWidget {
  const ShimmerGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GridView.builder(
      padding:    const EdgeInsets.all(AppConstants.gridSpacing),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount:   2,
        crossAxisSpacing: AppConstants.gridSpacing,
        mainAxisSpacing:  AppConstants.gridSpacing,
        childAspectRatio: 0.68,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor:     cs.surfaceContainerHighest,
        highlightColor: cs.surface,
        child: Card(
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 12, color: cs.surfaceContainerHighest,
                        width: double.infinity),
                    const SizedBox(height: 6),
                    Container(height: 12, color: cs.surfaceContainerHighest,
                        width: 80),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}