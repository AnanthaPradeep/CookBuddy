import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../trending_provider.dart";

/// Horizontal scrollable section displaying trending cuisines with badges
class TrendingCuisinesRow extends ConsumerWidget {
  const TrendingCuisinesRow({super.key, this.onCuisineTap, this.height = 200});

  final ValueChanged<String>? onCuisineTap;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trending = ref.watch(trendingCuisinesProvider);
    final scheme = Theme.of(context).colorScheme;

    return trending.when(
      data: (cuisines) {
        if (cuisines.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "🔥 Trending This Week",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    "See All",
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: height,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: cuisines.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final cuisine = cuisines[index];
                  return _TrendingCuisineCard(
                    cuisine: cuisine,
                    onTap: () => onCuisineTap?.call(cuisine.id),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          height: height,
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (err, _) => const SizedBox.shrink(),
    );
  }
}

/// Individual trending cuisine card with badge and metrics
class _TrendingCuisineCard extends StatelessWidget {
  const _TrendingCuisineCard({required this.cuisine, this.onTap});

  final TrendingCuisine cuisine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: scheme.surfaceContainer,
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Stack(
          children: [
            // Background image with overlay
            if (cuisine.imageUrl != null)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(
                    imageUrl: cuisine.imageUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) =>
                        Container(color: scheme.surfaceContainer),
                  ),
                ),
              ),

            // Gradient overlay for better text readability
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
            ),

            // Trend badge positioned at top-right
            Positioned(top: 8, right: 8, child: _TrendBadge(cuisine: cuisine)),

            // Cuisine name and metrics at bottom
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    cuisine.name,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (cuisine.percentageChange != 0)
                    Text(
                      "${cuisine.percentageChange > 0 ? "+" : ""}${cuisine.percentageChange}% this week",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  if (cuisine.viewCount > 0)
                    Text(
                      "${cuisine.viewCount.toString().replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), ',')} views",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated badge showing trend status
class _TrendBadge extends StatefulWidget {
  const _TrendBadge({required this.cuisine});

  final TrendingCuisine cuisine;

  @override
  State<_TrendBadge> createState() => _TrendBadgeState();
}

class _TrendBadgeState extends State<_TrendBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.cuisine.badgeEmoji,
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(width: 4),
            Text(
              widget.cuisine.trendBadge,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
