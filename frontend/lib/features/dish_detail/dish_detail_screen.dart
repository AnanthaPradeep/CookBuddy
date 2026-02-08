import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:url_launcher/url_launcher.dart";
import "package:wakelock_plus/wakelock_plus.dart";
import "../../core/localization/app_localizations.dart";
import "../../core/theme/app_theme.dart";
import "../../shared/loaders/section_loader.dart";
import "../../shared/media/network_video_player.dart";
import "../settings/settings_provider.dart";
import "dish_detail_provider.dart";

class DishDetailScreen extends ConsumerStatefulWidget {
  const DishDetailScreen({super.key, required this.dishId});

  final String dishId;

  @override
  ConsumerState<DishDetailScreen> createState() => _DishDetailScreenState();
}

class _DishDetailScreenState extends ConsumerState<DishDetailScreen> {
  bool cookMode = false;

  Future<void> _toggleCookMode() async {
    setState(() => cookMode = !cookMode);
    if (cookMode) {
      await WakelockPlus.enable();
    } else {
      await WakelockPlus.disable();
    }
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider) ?? Localizations.localeOf(context);
    final dishAsync = ref.watch(dishDetailProvider(widget.dishId));

    return dishAsync.when(
      loading: () => const Scaffold(body: SectionLoader()),
      error: (err, _) => Scaffold(body: Center(child: Text(err.toString()))),
      data: (dish) {
        final heroImage = dish.images.isNotEmpty ? dish.images.first : null;
        final videoUrl = dish.videoUrl;
        final isMp4 =
            videoUrl != null && videoUrl.toLowerCase().endsWith(".mp4");
        final visuals = context.appVisuals;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 320,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(dish.localizedName(locale.languageCode)),
                  background: heroImage != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            CachedNetworkImage(
                              imageUrl: heroImage,
                              fit: BoxFit.cover,
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: visuals.overlayGradient,
                              ),
                            ),
                          ],
                        )
                      : Container(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                        ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(cookMode ? Icons.lock : Icons.lock_open),
                    onPressed: _toggleCookMode,
                    tooltip: t.get("cookMode"),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isMp4) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: NetworkVideoPlayer(url: videoUrl),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (videoUrl != null) ...[
                        FilledButton.icon(
                          onPressed: () async {
                            final uri = Uri.parse(videoUrl);
                            await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                          },
                          icon: const Icon(Icons.play_circle_outline),
                          label: Text(t.get("watchVideo")),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Row(
                        children: [
                          _DetailPill(
                            icon: Icons.speed,
                            label: dish.difficulty,
                          ),
                          const SizedBox(width: 8),
                          _DetailPill(
                            icon: Icons.timer,
                            label: "${dish.cookTime} min",
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        t.get("ingredients"),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ...dish.ingredients.map(
                        (item) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.check_circle_outline),
                            title: Text(
                              item.localizedName(locale.languageCode),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t.get("steps"),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ...dish.steps.map(
                        (item) => Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.15),
                              child: Text(item.order.toString()),
                            ),
                            title: Text(
                              item.localizedText(locale.languageCode),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (dish.tips.isNotEmpty) ...[
                        Text(
                          t.get("tips"),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        ...dish.tips.map(
                          (item) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.lightbulb_outline),
                              title: Text(
                                item.localizedText(locale.languageCode),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _toggleCookMode,
                        icon: Icon(cookMode ? Icons.lock : Icons.lock_open),
                        label: Text(t.get("cookMode")),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailPill extends StatelessWidget {
  const _DetailPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}
