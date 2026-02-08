class Dish {
  Dish({
    required this.id,
    required this.name,
    required this.region,
    required this.country,
    required this.cuisine,
    required this.difficulty,
    required this.cookTime,
    required this.isVeg,
    required this.isPopular,
    required this.ingredients,
    required this.steps,
    required this.tips,
    required this.images,
    required this.videoUrl,
    required this.updatedAt,
  });

  final String id;
  final Map<String, String> name;
  final String region;
  final String country;
  final String cuisine;
  final String difficulty;
  final int cookTime;
  final bool isVeg;
  final bool isPopular;
  final List<Ingredient> ingredients;
  final List<StepItem> steps;
  final List<TipItem> tips;
  final List<String> images;
  final String? videoUrl;
  final DateTime updatedAt;

  factory Dish.fromJson(Map<String, dynamic> json) {
    return Dish(
      id: json["id"],
      name: Map<String, String>.from(json["name"] ?? {}),
      region: json["region"],
      country: json["country"],
      cuisine: json["cuisine"],
      difficulty: json["difficulty"],
      cookTime: json["cookTime"],
      isVeg: json["isVeg"] ?? false,
      isPopular: json["isPopular"] ?? false,
      ingredients: (json["ingredients"] as List<dynamic>? ?? [])
          .map((item) => Ingredient.fromJson(item))
          .toList(),
      steps: (json["steps"] as List<dynamic>? ?? [])
          .map((item) => StepItem.fromJson(item))
          .toList(),
      tips: (json["tips"] as List<dynamic>? ?? [])
          .map((item) => TipItem.fromJson(item))
          .toList(),
      images: (json["images"] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      videoUrl: json["videoUrl"],
      updatedAt: DateTime.tryParse(json["updatedAt"] ?? "") ?? DateTime.now(),
    );
  }

  String localizedName(String lang) {
    return name[lang] ?? name["en"] ?? name.values.firstOrNull ?? "";
  }
}

class Ingredient {
  Ingredient({required this.name, required this.order});
  final Map<String, String> name;
  final int order;

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: Map<String, String>.from(json["name"] ?? {}),
      order: json["order"],
    );
  }

  String localizedName(String lang) {
    return name[lang] ?? name["en"] ?? name.values.firstOrNull ?? "";
  }
}

class StepItem {
  StepItem({required this.order, required this.text});
  final int order;
  final Map<String, String> text;

  factory StepItem.fromJson(Map<String, dynamic> json) {
    return StepItem(
      order: json["order"],
      text: Map<String, String>.from(json["text"] ?? {}),
    );
  }

  String localizedText(String lang) {
    return text[lang] ?? text["en"] ?? text.values.firstOrNull ?? "";
  }
}

class TipItem {
  TipItem({required this.order, required this.text});
  final int order;
  final Map<String, String> text;

  factory TipItem.fromJson(Map<String, dynamic> json) {
    return TipItem(
      order: json["order"],
      text: Map<String, String>.from(json["text"] ?? {}),
    );
  }

  String localizedText(String lang) {
    return text[lang] ?? text["en"] ?? text.values.firstOrNull ?? "";
  }
}

extension FirstOrNullExtension<T> on Iterable<T> {
  T? get firstOrNull {
    if (isEmpty) return null;
    return first;
  }
}
