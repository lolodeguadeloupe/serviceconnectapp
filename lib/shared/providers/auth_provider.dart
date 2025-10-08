import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import '../../core/services/supabase_service.dart';
import '../../core/services/database_service.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;
  bool get isProvider => _currentUser?.userType == UserType.provider;
  bool get isClient => _currentUser?.userType == UserType.client;

  AuthProvider() {
    _initializeAuth();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void setCurrentUser(UserModel? user) {
    _currentUser = user;
    notifyListeners();
  }

  void _initializeAuth() {
    // Écouter les changements d'état d'authentification
    SupabaseService.authStateChanges.listen((AuthState authState) async {
      if (authState.session?.user != null) {
        await _loadUserProfile(authState.session!.user.id);
      } else {
        setCurrentUser(null);
      }
    });

    // Vérifier si l'utilisateur est déjà connecté
    final currentSession = SupabaseService.client.auth.currentSession;
    if (currentSession?.user != null) {
      _loadUserProfile(currentSession!.user.id);
    }
  }

  Future<void> _loadUserProfile(String userId) async {
    try {
      final userProfile = await DatabaseService.getUserProfile(userId);
      if (userProfile != null) {
        setCurrentUser(userProfile);
      }
    } catch (e) {
      print('Erreur lors du chargement du profil: $e');
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      setLoading(true);
      setError(null);
      
      final response = await SupabaseService.signIn(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        await _loadUserProfile(response.user!.id);
      } else {
        setError('Échec de la connexion');
      }
    } catch (e) {
      setError(_getErrorMessage(e));
    } finally {
      setLoading(false);
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required UserType userType,
  }) async {
    try {
      setLoading(true);
      setError(null);
      
      final response = await SupabaseService.signUp(
        email: email,
        password: password,
        userData: {
          'first_name': firstName,
          'last_name': lastName,
          'user_type': userType.toString().split('.').last,
        },
      );
      
      if (response.user != null) {
        // Le profil sera créé automatiquement par le trigger
        await _loadUserProfile(response.user!.id);
      } else {
        setError('Échec de l\'inscription');
      }
    } catch (e) {
      setError(_getErrorMessage(e));
    } finally {
      setLoading(false);
    }
  }

  Future<void> signOut() async {
    try {
      setLoading(true);
      
      await SupabaseService.signOut();
      setCurrentUser(null);
    } catch (e) {
      setError(_getErrorMessage(e));
    } finally {
      setLoading(false);
    }
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    try {
      setLoading(true);
      
      final success = await DatabaseService.updateUserProfile(updatedUser);
      if (success) {
        setCurrentUser(updatedUser);
      } else {
        setError('Échec de la mise à jour du profil');
      }
    } catch (e) {
      setError(_getErrorMessage(e));
    } finally {
      setLoading(false);
    }
  }

  String _getErrorMessage(dynamic error) {
    if (error is AuthException) {
      switch (error.message) {
        case 'Invalid login credentials':
          return 'Email ou mot de passe incorrect';
        case 'User already registered':
          return 'Cet email est déjà utilisé';
        case 'Email not confirmed':
          return 'Veuillez confirmer votre email';
        default:
          return error.message;
      }
    }
    return 'Une erreur inattendue s\'est produite';
  }
}