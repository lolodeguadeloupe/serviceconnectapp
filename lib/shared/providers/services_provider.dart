import 'package:flutter/foundation.dart';
import '../models/models.dart';

class ServicesProvider with ChangeNotifier {
  List<ServiceModel> _services = [];
  List<ServiceModel> _filteredServices = [];
  bool _isLoading = false;
  String? _errorMessage;
  ServiceCategory? _selectedCategory;
  String _searchQuery = '';
  double? _maxPrice;

  List<ServiceModel> get services => _filteredServices;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ServiceCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  double? get maxPrice => _maxPrice;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }


  Future<void> loadServices() async {
    try {
      setLoading(true);
      setError(null);
      
      // TODO: Load services from Firestore
      // Simulation de données pour test
      await Future.delayed(const Duration(seconds: 1));
      
      _services = [
        ServiceModel(
          id: '1',
          title: 'Plomberie d\'urgence',
          description: 'Intervention rapide pour tous vos problèmes de plomberie',
          category: ServiceCategory.artisan,
          basePrice: 50.0,
          priceType: PriceType.horaire,
          providerId: 'provider1',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          tags: ['urgence', 'plomberie', '24h'],
          duration: 120,
        ),
        ServiceModel(
          id: '2',
          title: 'Coiffure à domicile',
          description: 'Service de coiffure professionnel chez vous',
          category: ServiceCategory.beaute,
          basePrice: 30.0,
          priceType: PriceType.fixe,
          providerId: 'provider2',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          tags: ['coiffure', 'domicile', 'beauté'],
          duration: 90,
        ),
      ];
      
      _applyFilters();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  void searchServices(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void filterByCategory(ServiceCategory? category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void filterByPrice(double? maxPrice) {
    _maxPrice = maxPrice;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredServices = _services.where((service) {
      bool matchesSearch = _searchQuery.isEmpty ||
          service.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          service.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          service.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()));

      bool matchesCategory = _selectedCategory == null || service.category == _selectedCategory;

      bool matchesPrice = _maxPrice == null || service.basePrice <= _maxPrice!;

      return matchesSearch && matchesCategory && matchesPrice;
    }).toList();

    notifyListeners();
  }

  ServiceModel? getServiceById(String id) {
    try {
      return _services.firstWhere((service) => service.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> addService(ServiceModel service) async {
    try {
      setLoading(true);
      
      // TODO: Add service to Firestore
      
      _services.add(service);
      _applyFilters();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  Future<void> updateService(ServiceModel service) async {
    try {
      setLoading(true);
      
      // TODO: Update service in Firestore
      
      int index = _services.indexWhere((s) => s.id == service.id);
      if (index != -1) {
        _services[index] = service;
        _applyFilters();
      }
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  Future<void> deleteService(String serviceId) async {
    try {
      setLoading(true);
      
      // TODO: Delete service from Firestore
      
      _services.removeWhere((service) => service.id == serviceId);
      _applyFilters();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }
}