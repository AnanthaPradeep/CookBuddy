import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/localization/app_localizations.dart";
import "../../shared/cards/dish_card.dart";
import "../../shared/loaders/empty_state.dart";
import "../../shared/loaders/section_loader.dart";
import "../../shared/widgets/section_header.dart";
import "../../shared/widgets/search_field.dart";
import "../settings/settings_provider.dart";
import "search_provider.dart";

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key, required this.onDishTap});

  final ValueChanged<String> onDishTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider) ?? Localizations.localeOf(context);
    final query = ref.watch(searchQueryProvider);
    final results = ref.watch(searchResultsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
      physics: const BouncingScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.get("search"),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.get("discover"),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                child: const Icon(Icons.tune),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: AppSearchField(
            hintText: t.get("search"),
            onChanged: (value) =>
                ref.read(searchQueryProvider.notifier).state = value,
          ),
        ),
        SectionHeader(title: t.get("popular")),
        if (query.trim().isEmpty)
          const EmptyState()
        else
          results.when(
            data: (items) {
              if (items.isEmpty) return const EmptyState();
              return Column(
                children: items
                    .map(
                      (dish) => DishCard(
                        dish: dish,
                        languageCode: locale.languageCode,
                        onTap: () => onDishTap(dish.id),
                      ),
                    )
                    .toList(),
              );
            },
            loading: () => const SectionLoader(),
            error: (err, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text(err.toString()),
            ),
          ),
      ],
    );
  }
}
