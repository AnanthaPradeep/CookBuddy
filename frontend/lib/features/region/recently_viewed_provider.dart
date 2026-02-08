import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";

/// Recently viewed cuisines stored locally for quick access
/// Keeps last 6 cuisines viewed by the user
final recentlyViewedCuisinesProvider =
    StateNotifierProvider<RecentlyViewedNotifier, List<RecentlyViewedCuisine>>(
      (ref) => RecentlyViewedNotifier(),
    );

/// Notifier for managing recently viewed cuisines
class RecentlyViewedNotifier
    extends StateNotifier<List<RecentlyViewedCuisine>> {
  static const String _storageKey = "recently_viewed_cuisines";
  static const int _maxItems = 6;
  late SharedPreferences _prefs;

  RecentlyViewedNotifier() : super([]) {
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadFromStorage();
  }

  /// Load recently viewed from local storage
  Future<void> _loadFromStorage() async {
    try {
      final jsonList = _prefs.getStringList(_storageKey) ?? [];
      final cuisines = jsonList
          .map((json) => RecentlyViewedCuisine.fromJson(json))
          .toList();
      state = cuisines;
    } catch (e) {
      state = [];
    }
  }

  /// Save list to local storage
  Future<void> _saveToStorage() async {
    try {
      final jsonList = state.map((c) => c.toJson()).toList();
      await _prefs.setStringList(_storageKey, jsonList);
    } catch (e) {
      // Silently fail - local storage not critical
    }
  }

  /// Add or update a cuisine as viewed
  Future<void> addViewed(String cuisineId, String cuisineName) async {
    // Remove if already exists (to move it to front)
    state = state.where((c) => c.id != cuisineId).toList();

    // Add to front with current timestamp
    state = [
      RecentlyViewedCuisine(
        id: cuisineId,
        name: cuisineName,
        viewedAt: DateTime.now(),
      ),
      ...state,
    ];

    // Keep only last 6 items
    if (state.length > _maxItems) {
      state = state.sublist(0, _maxItems);
    }

    await _saveToStorage();
  }

  /// Clear all recently viewed
  Future<void> clearAll() async {
    state = [];
    await _prefs.remove(_storageKey);
  }
}

/// Model for recently viewed cuisine
class RecentlyViewedCuisine {
  final String id;
  final String name;
  final DateTime viewedAt;

  RecentlyViewedCuisine({
    required this.id,
    required this.name,
    required this.viewedAt,
  });

  /// Format time since viewed (e.g., "2 days ago")
  String getTimeSinceViewed() {
    final now = DateTime.now();
    final diff = now.difference(viewedAt);

    if (diff.inMinutes < 1) {
      return "Just now";
    } else if (diff.inHours < 1) {
      return "${diff.inMinutes}m ago";
    } else if (diff.inDays < 1) {
      return "${diff.inHours}h ago";
    } else if (diff.inDays < 7) {
      return "${diff.inDays}d ago";
    } else {
      return "${(diff.inDays / 7).floor()}w ago";
    }
  }

  factory RecentlyViewedCuisine.fromJson(String json) {
    final parts = json.split("|");
    return RecentlyViewedCuisine(
      id: parts[0],
      name: parts[1],
      viewedAt: DateTime.parse(parts[2]),
    );
  }

  String toJson() {
    return "$id|$name|${viewedAt.toIso8601String()}";
  }
}
