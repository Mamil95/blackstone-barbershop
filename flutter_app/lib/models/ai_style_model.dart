class AiStyleModel {
  final String id;
  final String name;
  final String subtitle;
  final int matchPercentage;
  final String imageUrl;
  final String notes;

  AiStyleModel({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.matchPercentage,
    required this.imageUrl,
    this.notes = 'Sesuaikan dengan bentuk wajah oval, berikan sedikit tekstur pada bagian atas.',
  });

  factory AiStyleModel.fromJson(Map<String, dynamic> json) {
    return AiStyleModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      subtitle: json['tagline'] ?? '',
      matchPercentage: json['match_percentage'] ?? 0,
      imageUrl: json['image_url'] ?? '',
      notes: json['barber_notes'] ?? '',
    );
  }

  static List<AiStyleModel> sampleRecommendations = [
    AiStyleModel(
      id: 'french-crop',
      name: 'French Crop',
      subtitle: 'Minimalist & Textured',
      matchPercentage: 98,
      imageUrl: 'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?auto=format&fit=crop&w=500&q=80',
      notes: 'Tekstur natural di bagian atas dengan pinggiran crop rapi.',
    ),
    AiStyleModel(
      id: 'pompadour',
      name: 'Pompadour',
      subtitle: 'Classic & Elegant',
      matchPercentage: 92,
      imageUrl: 'https://images.unsplash.com/photo-1622286342621-4bd786c2447c?auto=format&fit=crop&w=500&q=80',
      notes: 'Sesuaikan dengan bentuk wajah oval, berikan sedikit tekstur pada bagian atas.',
    ),
    AiStyleModel(
      id: 'undercut',
      name: 'Undercut',
      subtitle: 'Edgy & Sharp',
      matchPercentage: 85,
      imageUrl: 'https://images.unsplash.com/photo-1585747860715-2ba37e788b70?auto=format&fit=crop&w=500&q=80',
      notes: 'Kontras tajam dengan gradasi fade tinggi.',
    ),
    AiStyleModel(
      id: 'textured-quiff',
      name: 'Textured Quiff',
      subtitle: 'Casual & Dynamic',
      matchPercentage: 80,
      imageUrl: 'https://images.unsplash.com/photo-1567894340315-735d7c361db0?auto=format&fit=crop&w=500&q=80',
      notes: 'Tambahkan volume dengan hair powder pada akar rambut.',
    ),
    AiStyleModel(
      id: 'buzz-cut-fade',
      name: 'Buzz Cut Fade',
      subtitle: 'Clean & Bold',
      matchPercentage: 75,
      imageUrl: 'https://images.unsplash.com/photo-1618077360395-f3068be8e001?auto=format&fit=crop&w=500&q=80',
      notes: 'Perawatan harian cukup dengan pelembab kulit kepala.',
    ),
  ];
}
