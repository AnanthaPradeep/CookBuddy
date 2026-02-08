import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../data/models/dish.dart";
import "../../data/services/providers.dart";

final popularDishesProvider = FutureProvider<List<Dish>>((ref) async {
  final repo = ref.read(dishRepositoryProvider);
  return repo.getPopularDishes();
});

final selectedCuisineProvider = StateProvider<String?>((ref) => null);
