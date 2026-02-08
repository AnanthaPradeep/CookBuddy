import "../models/dish.dart";
import "../services/api_client.dart";

class DishRepository {
  DishRepository(this._client);

  final ApiClient _client;

  Future<List<Dish>> getPopularDishes({int page = 1, int limit = 10}) async {
    final response = await _client.get(
      "/dishes",
      query: {"page": page, "limit": limit, "isPopular": "true"},
    );

    final data = response.data["data"] as List<dynamic>;
    return data.map((item) => Dish.fromJson(item)).toList();
  }

  Future<List<Dish>> getDishesByCuisine({
    required String cuisine,
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _client.get(
      "/dishes",
      query: {"page": page, "limit": limit, "cuisine": cuisine},
    );

    final data = response.data["data"] as List<dynamic>;
    return data.map((item) => Dish.fromJson(item)).toList();
  }

  Future<Dish> getDishById(String id) async {
    final response = await _client.get("/dishes/$id");
    return Dish.fromJson(response.data);
  }

  Future<List<Dish>> search(
    String query, {
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _client.get(
      "/search",
      query: {"q": query, "page": page, "limit": limit},
    );

    final data = response.data["data"] as List<dynamic>;
    return data.map((item) => Dish.fromJson(item)).toList();
  }

  Future<Dish> createDish({
    required String name,
    required String description,
    required String cuisine,
    required String difficulty,
    required int cookTime,
    required int servings,
    required bool isVegetarian,
    required String regionId,
    required String countryId,
    required String cuisineId,
    required List<String> ingredients,
    required List<String> steps,
    List<String>? imagePaths,
  }) async {
    final response = await _client.post(
      "/dishes",
      data: {
        "difficulty": difficulty,
        "cookTime": cookTime,
        "isVeg": isVegetarian,
        "region": {
          "connect": {"id": regionId},
        },
        "country": {
          "connect": {"id": countryId},
        },
        "cuisine": {
          "connect": {"id": cuisineId},
        },
        "translations": {
          "create": [
            {"lang": "en", "name": name, "summary": description},
          ],
        },
        "ingredients": {
          "create": ingredients.asMap().entries.map((entry) {
            return {
              "order": entry.key + 1,
              "translations": {
                "create": [
                  {"lang": "en", "text": entry.value},
                ],
              },
            };
          }).toList(),
        },
        "steps": {
          "create": steps.asMap().entries.map((entry) {
            return {
              "order": entry.key + 1,
              "translations": {
                "create": [
                  {"lang": "en", "text": entry.value},
                ],
              },
            };
          }).toList(),
        },
      },
    );
    return Dish.fromJson(response.data);
  }
}
