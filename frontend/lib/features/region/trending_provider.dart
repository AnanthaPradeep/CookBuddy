import "package:flutter_riverpod/flutter_riverpod.dart";

/// Trending cuisines provider - fetches hot cuisines for the current week
final trendingCuisinesProvider = FutureProvider<List<TrendingCuisine>>((
  ref,
) async {
  try {
    // Mock implementation - returns sample trending cuisines
    // Future enhancement: Replace with actual API call when endpoint is ready
    await Future.delayed(
      const Duration(milliseconds: 800),
    ); // Simulate network delay
    return _getMockTrendingCuisines();
  } catch (e) {
    // Return empty list on error to allow UI to gracefully handle
    return [];
  }
});

/// Mock trending cuisines for development
List<TrendingCuisine> _getMockTrendingCuisines() {
  return [
    TrendingCuisine(
      id: "1",
      name: "Hyderabadi Biryani",
      imageUrl: "https://images.unsplash.com/photo-1589302168068-964664d93620",
      viewCount: 15420,
      trendScore: 92,
      trendBadge: "Hot",
      percentageChange: 35,
    ),
    TrendingCuisine(
      id: "2",
      name: "Thai Cuisine",
      imageUrl: "https://images.unsplash.com/photo-1455619452474-d2be8b1e4e31",
      viewCount: 12300,
      trendScore: 85,
      trendBadge: "Rising",
      percentageChange: 28,
    ),
    TrendingCuisine(
      id: "3",
      name: "Mediterranean",
      imageUrl: "https://images.unsplash.com/photo-1512621776951-a57141f2eefd",
      viewCount: 10800,
      trendScore: 78,
      trendBadge: "Hot",
      percentageChange: 18,
    ),
    TrendingCuisine(
      id: "4",
      name: "Modern Indian Fusion",
      imageUrl: "https://images.unsplash.com/photo-1585521537066-dba09a76c735",
      viewCount: 9500,
      trendScore: 71,
      trendBadge: "New",
      percentageChange: 42,
    ),
  ];
}

/// Cache key for trending cuisines to enable manual invalidation
final trendingCuisinesCacheProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

/// Refresh trending cuisines
final refreshTrendingProvider = FutureProvider((ref) async {
  ref.invalidate(trendingCuisinesProvider);
  return ref.watch(trendingCuisinesProvider);
});

/// Model for trending cuisine with engagement metrics
class TrendingCuisine {
  final String id;
  final String name;
  final String? imageUrl;
  final int viewCount;
  final int trendScore; // 1-100 scale
  final String trendBadge; // "Rising", "Hot", "New", "Top"
  final int percentageChange; // Week-over-week growth

  TrendingCuisine({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.viewCount,
    required this.trendScore,
    required this.trendBadge,
    required this.percentageChange,
  });

  /// Determines badge color based on trend badge type
  String get badgeColor {
    switch (trendBadge) {
      case "Hot":
        return "#FF6B35"; // Orange - primary accent
      case "Rising":
        return "#2ECC71"; // Green - growth
      case "New":
        return "#3498DB"; // Blue - new
      case "Top":
        return "#F39C12"; // Gold - top performer
      default:
        return "#95A5A6"; // Gray - default
    }
  }

  /// Emoji icon for trend badge
  String get badgeEmoji {
    switch (trendBadge) {
      case "Hot":
        return "🔥";
      case "Rising":
        return "📈";
      case "New":
        return "✨";
      case "Top":
        return "👑";
      default:
        return "⭐";
    }
  }

  factory TrendingCuisine.fromJson(Map<String, dynamic> json) {
    return TrendingCuisine(
      id: json["id"] as String,
      name: json["name"] as String,
      imageUrl: json["imageUrl"] as String?,
      viewCount: json["viewCount"] as int? ?? 0,
      trendScore: json["trendScore"] as int? ?? 50,
      trendBadge: json["trendBadge"] as String? ?? "Hot",
      percentageChange: json["percentageChange"] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "imageUrl": imageUrl,
    "viewCount": viewCount,
    "trendScore": trendScore,
    "trendBadge": trendBadge,
    "percentageChange": percentageChange,
  };
}
