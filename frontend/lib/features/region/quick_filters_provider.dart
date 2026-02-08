import "package:flutter_riverpod/flutter_riverpod.dart";

// Quick filter types for meal discovery
enum QuickFilterType {
  // Base filters
  quick, // <= 20 minutes
  easy, // Difficulty = Easy
  vegetarian,
  kidFriendly,
  // Mood/Occasion filters
  weekend, // Festive/heavy recipes
  festival, // Special occasion dishes
  healthy, // Low-calorie, nutrient-rich
}

class QuickFilter {
  final QuickFilterType type;
  final String label;
  final String icon; // emoji
  final bool isSelected;

  QuickFilter({
    required this.type,
    required this.label,
    required this.icon,
    this.isSelected = false,
  });

  QuickFilter copyWith({bool? isSelected}) {
    return QuickFilter(
      type: type,
      label: label,
      icon: icon,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

// Available quick filters
final quickFiltersProvider = Provider<List<QuickFilter>>((ref) {
  return [
    QuickFilter(type: QuickFilterType.quick, label: "Quick", icon: "⚡"),
    QuickFilter(type: QuickFilterType.easy, label: "Easy", icon: "👨‍🍳"),
    QuickFilter(
      type: QuickFilterType.vegetarian,
      label: "Vegetarian",
      icon: "🥗",
    ),
    QuickFilter(
      type: QuickFilterType.kidFriendly,
      label: "Kid-Friendly",
      icon: "👶",
    ),
  ];
});

// Additional mood/occasion filters
final moodFiltersProvider = Provider<List<QuickFilter>>((ref) {
  return [
    QuickFilter(type: QuickFilterType.weekend, label: "Weekend", icon: "🎉"),
    QuickFilter(type: QuickFilterType.festival, label: "Festival", icon: "🪔"),
    QuickFilter(type: QuickFilterType.healthy, label: "Healthy", icon: "💪"),
  ];
});

// Selected quick filters state
final selectedQuickFiltersProvider = StateProvider<Set<QuickFilterType>>(
  (ref) => {},
);

// Applied filters for dish filtering
final appliedQuickFiltersProvider = Provider<List<QuickFilter>>((ref) {
  final allFilters = ref.watch(quickFiltersProvider);
  final selectedTypes = ref.watch(selectedQuickFiltersProvider);

  return allFilters
      .map(
        (filter) =>
            filter.copyWith(isSelected: selectedTypes.contains(filter.type)),
      )
      .toList();
});

// Helper to get filter criteria
class QuickFilterCriteria {
  final bool maxCookTime20;
  final bool easyDifficulty;
  final bool vegetarianOnly;
  final bool kidFriendly;

  QuickFilterCriteria({
    required this.maxCookTime20,
    required this.easyDifficulty,
    required this.vegetarianOnly,
    required this.kidFriendly,
  });

  static QuickFilterCriteria fromFilters(Set<QuickFilterType> filters) {
    return QuickFilterCriteria(
      maxCookTime20: filters.contains(QuickFilterType.quick),
      easyDifficulty: filters.contains(QuickFilterType.easy),
      vegetarianOnly: filters.contains(QuickFilterType.vegetarian),
      kidFriendly: filters.contains(QuickFilterType.kidFriendly),
    );
  }

  String toQueryString() {
    final parts = <String>[];
    if (maxCookTime20) parts.add("cookTime=20");
    if (easyDifficulty) parts.add("difficulty=Easy");
    if (vegetarianOnly) parts.add("vegetarian=true");
    if (kidFriendly) parts.add("kidFriendly=true");
    return parts.join("&");
  }
}

// Helper to get mood filter criteria
class MoodFilterCriteria {
  final bool weekend;
  final bool festival;
  final bool healthy;

  MoodFilterCriteria({
    required this.weekend,
    required this.festival,
    required this.healthy,
  });

  static MoodFilterCriteria fromFilters(Set<QuickFilterType> filters) {
    return MoodFilterCriteria(
      weekend: filters.contains(QuickFilterType.weekend),
      festival: filters.contains(QuickFilterType.festival),
      healthy: filters.contains(QuickFilterType.healthy),
    );
  }

  String toQueryString() {
    final parts = <String>[];
    if (weekend) parts.add("occasion=weekend");
    if (festival) parts.add("occasion=festival");
    if (healthy) parts.add("healthFocus=true");
    return parts.join("&");
  }
}
