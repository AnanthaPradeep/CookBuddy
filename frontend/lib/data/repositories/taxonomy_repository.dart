import "../models/taxonomy.dart";
import "../services/api_client.dart";

class TaxonomyRepository {
  TaxonomyRepository(this._client);

  final ApiClient _client;

  Future<List<TaxonomyItem>> getRegions() async {
    final response = await _client.get("/regions");
    final data = response.data["data"] as List<dynamic>;
    return data.map((item) => TaxonomyItem.fromJson(item)).toList();
  }

  Future<List<TaxonomyItem>> getCountries({String? region}) async {
    final response = await _client.get(
      "/countries",
      query: region != null ? {"region": region} : null,
    );
    final data = response.data["data"] as List<dynamic>;
    return data.map((item) => TaxonomyItem.fromJson(item)).toList();
  }

  Future<List<TaxonomyItem>> getCuisines({String? country}) async {
    final response = await _client.get(
      "/cuisines",
      query: country != null ? {"country": country} : null,
    );
    final data = response.data["data"] as List<dynamic>;
    return data.map((item) => TaxonomyItem.fromJson(item)).toList();
  }
}
