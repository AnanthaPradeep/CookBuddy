import "package:flutter_riverpod/flutter_riverpod.dart";
import "../repositories/dish_repository.dart";
import "../repositories/taxonomy_repository.dart";
import "api_client.dart";

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final dishRepositoryProvider = Provider<DishRepository>((ref) {
  return DishRepository(ref.read(apiClientProvider));
});

final taxonomyRepositoryProvider = Provider<TaxonomyRepository>((ref) {
  return TaxonomyRepository(ref.read(apiClientProvider));
});
