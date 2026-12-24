class CitySuggestion {
  const CitySuggestion({
    required this.name,
    this.region = '',
    this.country = '',
  });

  final String name;
  final String region;
  final String country;

  factory CitySuggestion.fromJson(Map<String, dynamic> json) {
    return CitySuggestion(
      name: json['name'].toString(),
      region: json['admin1']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
    );
  }
}
