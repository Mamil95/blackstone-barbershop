class ServiceModel {
  final int id;
  final String name;
  final String subtitle;
  final double price;
  final bool isAiRecommendation;
  final bool isIncluded;

  ServiceModel({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.price,
    this.isAiRecommendation = false,
    this.isIncluded = false,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] ?? 1,
      name: json['name'] ?? '',
      subtitle: json['subtitle'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      isAiRecommendation: json['isAiRecommendation'] ?? false,
      isIncluded: json['isIncluded'] ?? false,
    );
  }

  static List<ServiceModel> defaultServices = [
    ServiceModel(
      id: 1,
      name: 'Gentleman Cut',
      subtitle: '45 Minutes Service',
      price: 150000.0,
      isAiRecommendation: false,
      isIncluded: false,
    ),
    ServiceModel(
      id: 2,
      name: 'Beard Trim & Shape',
      subtitle: '20 Minutes Service',
      price: 50000.0,
      isAiRecommendation: false,
      isIncluded: false,
    ),
    ServiceModel(
      id: 3,
      name: 'Pompadour Styling',
      subtitle: '15 Minutes Service',
      price: 35000.0,
      isAiRecommendation: false,
      isIncluded: false,
    ),
  ];
}
