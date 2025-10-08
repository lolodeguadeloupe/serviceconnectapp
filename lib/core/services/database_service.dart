import 'dart:math' as math;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../shared/models/models.dart';
import 'supabase_service.dart';

class DatabaseService {
  static final SupabaseClient _client = SupabaseService.client;

  // ===============================================
  // PROFILS UTILISATEUR
  // ===============================================
  
  static Future<UserModel?> getUserProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      
      return UserModel.fromJson(response);
    } catch (e) {
      print('Erreur lors de la récupération du profil: $e');
      return null;
    }
  }

  static Future<bool> updateUserProfile(UserModel user) async {
    try {
      await _client
          .from('profiles')
          .update(user.toJson())
          .eq('id', user.id);
      return true;
    } catch (e) {
      print('Erreur lors de la mise à jour du profil: $e');
      return false;
    }
  }

  static Future<List<UserModel>> getProviders() async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('user_type', 'provider');
      
      return response.map<UserModel>((json) => UserModel.fromJson(json)).toList();
    } catch (e) {
      print('Erreur lors de la récupération des prestataires: $e');
      return [];
    }
  }

  // ===============================================
  // SERVICES
  // ===============================================
  
  static Future<List<ServiceModel>> getServices({
    ServiceCategory? category,
    String? searchQuery,
    double? maxPrice,
    String? providerId,
  }) async {
    try {
      var query = _client.from('services').select();

      // Filtres
      if (category != null) {
        query = query.eq('category', category.toString().split('.').last);
      }
      if (providerId != null) {
        query = query.eq('provider_id', providerId);
      }
      if (maxPrice != null) {
        query = query.lte('base_price', maxPrice);
      }
      
      // Status actif par défaut
      query = query.eq('status', 'active');

      final response = await query;
      var services = response.map<ServiceModel>((json) => ServiceModel.fromJson(json)).toList();

      // Filtre de recherche textuelle (côté client pour plus de flexibilité)
      if (searchQuery != null && searchQuery.isNotEmpty) {
        services = services.where((service) =>
          service.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          service.description.toLowerCase().contains(searchQuery.toLowerCase()) ||
          service.tags.any((tag) => tag.toLowerCase().contains(searchQuery.toLowerCase()))
        ).toList();
      }

      return services;
    } catch (e) {
      print('Erreur lors de la récupération des services: $e');
      return [];
    }
  }

  static Future<ServiceModel?> getService(String serviceId) async {
    try {
      final response = await _client
          .from('services')
          .select()
          .eq('id', serviceId)
          .single();
      
      return ServiceModel.fromJson(response);
    } catch (e) {
      print('Erreur lors de la récupération du service: $e');
      return null;
    }
  }

  static Future<String?> createService(ServiceModel service) async {
    try {
      final response = await _client
          .from('services')
          .insert(service.toJson())
          .select()
          .single();
      
      return response['id'];
    } catch (e) {
      print('Erreur lors de la création du service: $e');
      return null;
    }
  }

  static Future<bool> updateService(ServiceModel service) async {
    try {
      await _client
          .from('services')
          .update(service.toJson())
          .eq('id', service.id);
      return true;
    } catch (e) {
      print('Erreur lors de la mise à jour du service: $e');
      return false;
    }
  }

  static Future<bool> deleteService(String serviceId) async {
    try {
      await _client
          .from('services')
          .delete()
          .eq('id', serviceId);
      return true;
    } catch (e) {
      print('Erreur lors de la suppression du service: $e');
      return false;
    }
  }

  // ===============================================
  // RÉSERVATIONS
  // ===============================================
  
  static Future<List<BookingModel>> getBookings({
    String? clientId,
    String? providerId,
    BookingStatus? status,
  }) async {
    try {
      var query = _client.from('bookings').select();

      if (clientId != null) {
        query = query.eq('client_id', clientId);
      }
      if (providerId != null) {
        query = query.eq('provider_id', providerId);
      }
      if (status != null) {
        query = query.eq('status', status.toString().split('.').last);
      }

      final response = await query.order('created_at', ascending: false);
      return response.map<BookingModel>((json) => BookingModel.fromJson(json)).toList();
    } catch (e) {
      print('Erreur lors de la récupération des réservations: $e');
      return [];
    }
  }

  static Future<BookingModel?> getBooking(String bookingId) async {
    try {
      final response = await _client
          .from('bookings')
          .select()
          .eq('id', bookingId)
          .single();
      
      return BookingModel.fromJson(response);
    } catch (e) {
      print('Erreur lors de la récupération de la réservation: $e');
      return null;
    }
  }

  static Future<String?> createBooking(BookingModel booking) async {
    try {
      final response = await _client
          .from('bookings')
          .insert(booking.toJson())
          .select()
          .single();
      
      return response['id'];
    } catch (e) {
      print('Erreur lors de la création de la réservation: $e');
      return null;
    }
  }

  static Future<bool> updateBooking(BookingModel booking) async {
    try {
      await _client
          .from('bookings')
          .update(booking.toJson())
          .eq('id', booking.id);
      return true;
    } catch (e) {
      print('Erreur lors de la mise à jour de la réservation: $e');
      return false;
    }
  }

  // ===============================================
  // AVIS
  // ===============================================
  
  static Future<List<ReviewModel>> getReviews({
    String? serviceId,
    String? providerId,
  }) async {
    try {
      var query = _client.from('reviews').select();

      if (serviceId != null) {
        query = query.eq('service_id', serviceId);
      }
      if (providerId != null) {
        query = query.eq('provider_id', providerId);
      }

      final response = await query.order('created_at', ascending: false);
      return response.map<ReviewModel>((json) => ReviewModel.fromJson(json)).toList();
    } catch (e) {
      print('Erreur lors de la récupération des avis: $e');
      return [];
    }
  }

  static Future<String?> createReview(ReviewModel review) async {
    try {
      final response = await _client
          .from('reviews')
          .insert(review.toJson())
          .select()
          .single();
      
      return response['id'];
    } catch (e) {
      print('Erreur lors de la création de l\'avis: $e');
      return null;
    }
  }

  // ===============================================
  // RECHERCHE GÉOGRAPHIQUE
  // ===============================================
  
  static Future<List<ServiceModel>> getServicesNearLocation({
    required double latitude,
    required double longitude,
    double radiusKm = 50,
    ServiceCategory? category,
  }) async {
    try {
      // Note: Pour une recherche géographique plus précise, 
      // vous pouvez utiliser PostGIS avec Supabase
      var query = _client.from('services').select();
      
      if (category != null) {
        query = query.eq('category', category.toString().split('.').last);
      }
      
      query = query.eq('status', 'active');

      final response = await query;
      var services = response.map<ServiceModel>((json) => ServiceModel.fromJson(json)).toList();

      // Filtrer par distance (calcul côté client pour simplicité)
      services = services.where((service) {
        if (service.latitude == null || service.longitude == null) return false;
        
        double distance = _calculateDistance(
          latitude, longitude,
          service.latitude!, service.longitude!
        );
        
        return distance <= radiusKm;
      }).toList();

      return services;
    } catch (e) {
      print('Erreur lors de la recherche géographique: $e');
      return [];
    }
  }

  // Calcul de distance simplifiée (formule de Haversine)
  static double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // km
    
    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);
    
    double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) * math.cos(_degreesToRadians(lat2)) *
        math.sin(dLon / 2) * math.sin(dLon / 2);
    
    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    
    return earthRadius * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }
}