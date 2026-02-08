import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../quick_filters_provider.dart";

// Track active filter tab (base or mood)
final activeFilterTabProvider = StateProvider<FilterTab>(
  (ref) => FilterTab.base,
);

enum FilterTab { base, mood }

class QuickFiltersRow extends ConsumerWidget {
  const QuickFiltersRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(activeFilterTabProvider);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Tab selector
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: SegmentedButton<FilterTab>(
            segments: const <ButtonSegment<FilterTab>>[
              ButtonSegment<FilterTab>(
                value: FilterTab.base,
                label: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text("Find"),
                ),
              ),
              ButtonSegment<FilterTab>(
                value: FilterTab.mood,
                label: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text("Mood"),
                ),
              ),
            ],
            selected: <FilterTab>{activeTab},
            onSelectionChanged: (Set<FilterTab> newSelection) {
              ref.read(activeFilterTabProvider.notifier).state =
                  newSelection.first;
            },
            style: SegmentedButton.styleFrom(
              backgroundColor: scheme.surfaceContainer,
              foregroundColor: scheme.onSurfaceVariant,
              selectedForegroundColor: scheme.onPrimary,
              selectedBackgroundColor: scheme.primary,
            ),
          ),
        ),
        // Filters for active tab
        SizedBox(
          height: 48,
          child: activeTab == FilterTab.base
              ? _BaseFiltersView()
              : _MoodFiltersView(),
        ),
      ],
    );
  }
}

/// Base filters (Quick, Easy, Vegetarian, Kid-Friendly)
class _BaseFiltersView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(appliedQuickFiltersProvider);

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      scrollDirection: Axis.horizontal,
      itemBuilder: (context, index) {
        final filter = filters[index];
        return _QuickFilterChip(
          filter: filter,
          onPressed: () {
            ref.read(selectedQuickFiltersProvider.notifier).update((selected) {
              if (selected.contains(filter.type)) {
                final updated = <QuickFilterType>{...selected};
                updated.remove(filter.type);
                return updated;
              } else {
                return {...selected, filter.type};
              }
            });
          },
        );
      },
      separatorBuilder: (context, _) => const SizedBox(width: 8),
      itemCount: filters.length,
    );
  }
}

/// Mood filters (Weekend, Festival, Healthy)
class _MoodFiltersView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moodFilters = ref.watch(moodFiltersProvider);
    final selectedTypes = ref.watch(selectedQuickFiltersProvider);

    final appliedMoodFilters = moodFilters
        .map(
          (filter) =>
              filter.copyWith(isSelected: selectedTypes.contains(filter.type)),
        )
        .toList();

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      scrollDirection: Axis.horizontal,
      itemBuilder: (context, index) {
        final filter = appliedMoodFilters[index];
        return _QuickFilterChip(
          filter: filter,
          onPressed: () {
            ref.read(selectedQuickFiltersProvider.notifier).update((selected) {
              if (selected.contains(filter.type)) {
                final updated = <QuickFilterType>{...selected};
                updated.remove(filter.type);
                return updated;
              } else {
                return {...selected, filter.type};
              }
            });
          },
        );
      },
      separatorBuilder: (context, _) => const SizedBox(width: 8),
      itemCount: appliedMoodFilters.length,
    );
  }
}

class _QuickFilterChip extends StatelessWidget {
  const _QuickFilterChip({required this.filter, required this.onPressed});

  final QuickFilter filter;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: filter.isSelected
                  ? const Color(0xFFFF6B35).withValues(alpha: 0.15)
                  : scheme.surfaceContainerHighest,
              border: Border.all(
                color: filter.isSelected
                    ? const Color(0xFFFF6B35)
                    : scheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(filter.icon, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  filter.label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: filter.isSelected
                        ? const Color(0xFFFF6B35)
                        : scheme.onSurface,
                    fontWeight: filter.isSelected
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
