class BookingModel {
  final String id;
  final String serviceId;
  final String clientId;
  final String providerId;
  final DateTime requestedDate;
  final String? requestedTime;
  final BookingStatus status;
  final double totalPrice;
  final String? notes;
  final String? address;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? cancelReason;
  final PaymentStatus paymentStatus;

  BookingModel({
    required this.id,
    required this.serviceId,
    required this.clientId,
    required this.providerId,
    required this.requestedDate,
    this.requestedTime,
    this.status = BookingStatus.pending,
    required this.totalPrice,
    this.notes,
    this.address,
    this.latitude,
    this.longitude,
    required this.createdAt,
    required this.updatedAt,
    this.cancelReason,
    this.paymentStatus = PaymentStatus.pending,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceId': serviceId,
      'clientId': clientId,
      'providerId': providerId,
      'requestedDate': requestedDate.toIso8601String(),
      'requestedTime': requestedTime,
      'status': status.toString(),
      'totalPrice': totalPrice,
      'notes': notes,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'cancelReason': cancelReason,
      'paymentStatus': paymentStatus.toString(),
    };
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'],
      serviceId: json['serviceId'],
      clientId: json['clientId'],
      providerId: json['providerId'],
      requestedDate: DateTime.parse(json['requestedDate']),
      requestedTime: json['requestedTime'],
      status: BookingStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => BookingStatus.pending,
      ),
      totalPrice: json['totalPrice'].toDouble(),
      notes: json['notes'],
      address: json['address'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      cancelReason: json['cancelReason'],
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.toString() == json['paymentStatus'],
        orElse: () => PaymentStatus.pending,
      ),
    );
  }

  BookingModel copyWith({
    BookingStatus? status,
    double? totalPrice,
    String? notes,
    String? cancelReason,
    PaymentStatus? paymentStatus,
  }) {
    return BookingModel(
      id: id,
      serviceId: serviceId,
      clientId: clientId,
      providerId: providerId,
      requestedDate: requestedDate,
      requestedTime: requestedTime,
      status: status ?? this.status,
      totalPrice: totalPrice ?? this.totalPrice,
      notes: notes ?? this.notes,
      address: address,
      latitude: latitude,
      longitude: longitude,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      cancelReason: cancelReason ?? this.cancelReason,
      paymentStatus: paymentStatus ?? this.paymentStatus,
    );
  }
}

enum BookingStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
}

enum PaymentStatus {
  pending,
  paid,
  refunded,
  failed,
}