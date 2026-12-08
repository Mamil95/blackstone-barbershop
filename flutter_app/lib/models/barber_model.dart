class BarberModel {
  final int id;
  final String name;
  final String title;
  final int experienceYears;
  final double rating;
  final int totalReviews;
  final int totalJobs;
  final double transportFee;
  final String avatarUrl;
  final bool isOnline;
  final String distanceText;

  BarberModel({
    required this.id,
    required this.name,
    required this.title,
    required this.experienceYears,
    required this.rating,
    required this.totalReviews,
    required this.totalJobs,
    required this.transportFee,
    required this.avatarUrl,
    this.isOnline = true,
    this.distanceText = '~15 mins away',
  });

  factory BarberModel.fromJson(Map<String, dynamic> json) {
    return BarberModel(
      id: json['id'] ?? 1,
      name: json['name'] ?? 'Marco Veratti',
      title: json['title'] ?? 'Senior Stylist',
      experienceYears: json['experienceYears'] ?? 8,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
      totalReviews: json['totalReviews'] ?? 450,
      totalJobs: json['totalJobs'] ?? 680,
      transportFee: (json['transportFee'] as num?)?.toDouble() ?? 25000.0,
      avatarUrl: json['avatarUrl'] ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
      isOnline: json['isOnline'] ?? true,
      distanceText: json['distanceText'] ?? '~15 mins away',
    );
  }

  // Sample static data for offline/mock display
  static BarberModel marcoVeratti = BarberModel(
    id: 1,
    name: 'Marco Veratti',
    title: 'Senior Stylist',
    experienceYears: 8,
    rating: 4.9,
    totalReviews: 450,
    totalJobs: 6,
    transportFee: 25000.0,
    avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
    isOnline: true,
    distanceText: '~15 mins away',
  );
}
