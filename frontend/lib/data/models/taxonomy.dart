class TaxonomyItem {
  TaxonomyItem({required this.id, required this.name});

  final String id;
  final String name;

  factory TaxonomyItem.fromJson(Map<String, dynamic> json) {
    return TaxonomyItem(id: json["id"], name: json["name"]);
  }
}
