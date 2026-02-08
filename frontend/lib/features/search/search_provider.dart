import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../data/models/dish.dart";
import "../../data/services/providers.dart";

final searchQueryProvider = StateProvider<String>((ref) => "");

final searchResultsProvider = FutureProvider<List<Dish>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return [];
  final repo = ref.read(dishRepositoryProvider);
  return repo.search(query.trim());
});
