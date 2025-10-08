class ServiceModel {
  final String id;
  final String title;
  final String description;
  final ServiceCategory category;
  final double basePrice;
  final PriceType priceType;
  final String providerId;
  final List<String> imageUrls;
  final List<String> tags;
  final ServiceStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int duration; // en minutes
  final bool isAvailableOnWeekends;
  final String? location;
  final double? latitude;
  final double? longitude;
  final int maxDistance; // en km

  ServiceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.basePrice,
    required this.priceType,
    required this.providerId,
    this.imageUrls = const [],
    this.tags = const [],
    this.status = ServiceStatus.active,
    required this.createdAt,
    required this.updatedAt,
    this.duration = 60,
    this.isAvailableOnWeekends = true,
    this.location,
    this.latitude,
    this.longitude,
    this.maxDistance = 50,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.toString(),
      'basePrice': basePrice,
      'priceType': priceType.toString(),
      'providerId': providerId,
      'imageUrls': imageUrls,
      'tags': tags,
      'status': status.toString(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'duration': duration,
      'isAvailableOnWeekends': isAvailableOnWeekends,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'maxDistance': maxDistance,
    };
  }

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      category: ServiceCategory.values.firstWhere(
        (e) => e.toString() == json['category'],
      ),
      basePrice: json['basePrice'].toDouble(),
      priceType: PriceType.values.firstWhere(
        (e) => e.toString() == json['priceType'],
      ),
      providerId: json['providerId'],
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
      status: ServiceStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => ServiceStatus.active,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      duration: json['duration'] ?? 60,
      isAvailableOnWeekends: json['isAvailableOnWeekends'] ?? true,
      location: json['location'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      maxDistance: json['maxDistance'] ?? 50,
    );
  }
}

enum ServiceCategory {
  artisan,
  beaute,
  nettoyage,
  jardinage,
  informatique,
  sante,
  education,
  transport,
  evenementiel,
  autre,
}

enum PriceType {
  fixe,
  horaire,
  surDevis,
}

enum ServiceStatus {
  active,
  pause,
  inactive,
}