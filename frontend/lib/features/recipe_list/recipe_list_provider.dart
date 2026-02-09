import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../data/models/dish.dart";
import "../../data/services/providers.dart";

enum ViewType { grid, list }

final newRecipesProvider = FutureProvider<List<Dish>>((ref) async {
  final repo = ref.read(dishRepositoryProvider);
  final allDishes = await repo.getPopularDishes();
  // Sort by newest (assuming dishes have a creation date or we sort by reverse order)
  return allDishes.toList()..shuffle(); // Simulate new recipes
});

final popularDishesProvider = FutureProvider<List<Dish>>((ref) async {
  final repo = ref.read(dishRepositoryProvider);
  return repo.getPopularDishes();
});

final recipeListViewTypeProvider = StateProvider<ViewType>(
  (ref) => ViewType.grid,
);

final recipeListSearchProvider = StateProvider<String>((ref) => "");

final recipeListSelectedCuisineProvider = StateProvider<String?>((ref) => null);

final filteredNewRecipesProvider = FutureProvider<List<Dish>>((ref) async {
  final recipes = await ref.watch(newRecipesProvider.future);
  final search = ref.watch(recipeListSearchProvider);
  final cuisine = ref.watch(recipeListSelectedCuisineProvider);

  var filtered = recipes;

  if (search.isNotEmpty) {
    filtered = filtered.where((dish) {
      final dishName = (dish.name['en'] ?? '').toLowerCase();
      final dishCuisine = dish.cuisine.toLowerCase();
      final searchLower = search.toLowerCase();
      return dishName.contains(searchLower) ||
          dishCuisine.contains(searchLower);
    }).toList();
  }

  if (cuisine != null && cuisine.isNotEmpty) {
    filtered = filtered.where((dish) => dish.cuisine == cuisine).toList();
  }

  return filtered;
});

final filteredPopularDishesProvider = FutureProvider<List<Dish>>((ref) async {
  final dishes = await ref.watch(popularDishesProvider.future);
  final search = ref.watch(recipeListSearchProvider);
  final cuisine = ref.watch(recipeListSelectedCuisineProvider);

  var filtered = dishes;

  if (search.isNotEmpty) {
    filtered = filtered.where((dish) {
      final dishName = (dish.name['en'] ?? '').toLowerCase();
      final dishCuisine = dish.cuisine.toLowerCase();
      final searchLower = search.toLowerCase();
      return dishName.contains(searchLower) ||
          dishCuisine.contains(searchLower);
    }).toList();
  }

  if (cuisine != null && cuisine.isNotEmpty) {
    filtered = filtered.where((dish) => dish.cuisine == cuisine).toList();
  }

  return filtered;
});
