import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../data/models/dish.dart";
import "../../data/services/providers.dart";

final dishDetailProvider = FutureProvider.family<Dish, String>((ref, id) async {
  final repo = ref.read(dishRepositoryProvider);
  return repo.getDishById(id);
});
