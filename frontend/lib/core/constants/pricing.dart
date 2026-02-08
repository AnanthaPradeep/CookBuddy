class PlanPrice {
  const PlanPrice({
    required this.monthly,
    required this.yearly,
    required this.currency,
  });

  final num monthly;
  final num yearly;
  final String currency;
}

class PricingCatalog {
  static const String defaultCountry = "India";

  static const Map<String, PlanPrice> byCountry = {
    "India": PlanPrice(monthly: 149, yearly: 999, currency: "INR"),
    "United States": PlanPrice(monthly: 2.99, yearly: 19.99, currency: "USD"),
    "United Kingdom": PlanPrice(monthly: 2.49, yearly: 17.99, currency: "GBP"),
    "Ireland": PlanPrice(monthly: 2.79, yearly: 19.99, currency: "EUR"),
    "Germany": PlanPrice(monthly: 2.79, yearly: 19.99, currency: "EUR"),
    "France": PlanPrice(monthly: 2.79, yearly: 19.99, currency: "EUR"),
    "United Arab Emirates": PlanPrice(monthly: 10, yearly: 79, currency: "AED"),
    "Nigeria": PlanPrice(monthly: 1200, yearly: 9500, currency: "NGN"),
    "Japan": PlanPrice(monthly: 280, yearly: 1990, currency: "JPY"),
  };

  static PlanPrice resolve(String? country) {
    if (country == null) {
      return byCountry[defaultCountry]!;
    }
    return byCountry[country] ?? byCountry[defaultCountry]!;
  }
}
