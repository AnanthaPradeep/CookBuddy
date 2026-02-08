import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../data/models/taxonomy.dart";
import "../../data/services/providers.dart";

final regionsProvider = FutureProvider<List<TaxonomyItem>>((ref) async {
  final repo = ref.read(taxonomyRepositoryProvider);
  return repo.getRegions();
});

final selectedRegionProvider = StateProvider<TaxonomyItem?>((ref) => null);

final countriesProvider = FutureProvider<List<TaxonomyItem>>((ref) async {
  final repo = ref.read(taxonomyRepositoryProvider);
  final region = ref.watch(selectedRegionProvider);
  return repo.getCountries(region: region?.name);
});

final selectedCountryProvider = StateProvider<TaxonomyItem?>((ref) => null);

final cuisinesProvider = FutureProvider<List<TaxonomyItem>>((ref) async {
  final repo = ref.read(taxonomyRepositoryProvider);
  final country = ref.watch(selectedCountryProvider);
  return repo.getCuisines(country: country?.name);
});

final selectedCuisineProvider = StateProvider<TaxonomyItem?>((ref) => null);

final cuisineDishesProvider = FutureProvider((ref) async {
  final cuisine = ref.watch(selectedCuisineProvider);
  if (cuisine == null) return [];
  final repo = ref.read(dishRepositoryProvider);
  return repo.getDishesByCuisine(cuisine: cuisine.name);
});
// Context-aware headers for sections
final sectionTitlesProvider = Provider<SectionTitles>((ref) {
  final region = ref.watch(selectedRegionProvider);
  final country = ref.watch(selectedCountryProvider);
  final cuisine = ref.watch(selectedCuisineProvider);

  return SectionTitles(
    region: region?.name ?? "Regions",
    country: country?.name ?? "Countries",
    cuisine: cuisine?.name ?? "Cuisines",
    popularContext: _getPopularContext(region, country, cuisine),
  );
});

String _getPopularContext(
  TaxonomyItem? region,
  TaxonomyItem? country,
  TaxonomyItem? cuisine,
) {
  if (cuisine != null) {
    return "Popular ${cuisine.name} Dishes";
  } else if (country != null) {
    return "Popular in ${country.name}";
  } else if (region != null) {
    return "Popular in ${region.name}";
  }
  return "Popular Dishes";
}

class SectionTitles {
  final String region;
  final String country;
  final String cuisine;
  final String popularContext;

  SectionTitles({
    required this.region,
    required this.country,
    required this.cuisine,
    required this.popularContext,
  });
}
