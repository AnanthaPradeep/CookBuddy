import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../recently_viewed_provider.dart";

/// Horizontal scrollable section showing recently viewed cuisines
class RecentlyViewedRow extends ConsumerWidget {
  const RecentlyViewedRow({super.key, this.onCuisineTap, this.height = 140});

  final ValueChanged<String>? onCuisineTap;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentlyViewed = ref.watch(recentlyViewedCuisinesProvider);
    final scheme = Theme.of(context).colorScheme;

    if (recentlyViewed.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "⏱ Recently Viewed",
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (recentlyViewed.length > 3)
                GestureDetector(
                  onTap: () {
                    ref
                        .read(recentlyViewedCuisinesProvider.notifier)
                        .clearAll();
                  },
                  child: Text(
                    "Clear",
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: recentlyViewed.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final cuisine = recentlyViewed[index];
              return _RecentlyViewedChip(
                cuisine: cuisine,
                onTap: () => onCuisineTap?.call(cuisine.id),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Individual recently viewed cuisine chip
class _RecentlyViewedChip extends StatelessWidget {
  const _RecentlyViewedChip({required this.cuisine, this.onTap});

  final RecentlyViewedCuisine cuisine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: scheme.surfaceContainer,
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Emoji or icon placeholder
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.local_dining,
                color: Color(0xFFFF6B35),
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            // Cuisine name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                cuisine.name,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 4),
            // Time since viewed
            Text(
              cuisine.getTimeSinceViewed(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
