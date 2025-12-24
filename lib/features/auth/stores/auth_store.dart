import 'package:mobx/mobx.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/network/dio_client.dart';
import '../models/auth_response.dart';
import '../models/user.dart';
import '../services/auth_api_service.dart';

part 'auth_store.g.dart';

/// MobX store for managing authentication state
class AuthStore = _AuthStore with _$AuthStore;

abstract class _AuthStore with Store {
  final AuthApiService _authApiService;
  final TokenStorage _tokenStorage;
  
  _AuthStore({
    AuthApiService? authApiService,
    TokenStorage? tokenStorage,
  })  : _authApiService = authApiService ?? AuthApiService(),
        _tokenStorage = tokenStorage ?? TokenStorage();
  
  // Observable state
  @observable
  User? user;
  
  @observable
  bool isLoading = false;
  
  @observable
  String? errorMessage;
  
  @observable
  bool _isInitialized = false;
  
  // Computed properties
  @computed
  bool get isAuthenticated => user != null;
  
  @computed
  bool get isInitialized => _isInitialized && !isLoading;
  
  // Actions
  @action
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    isLoading = true;
    errorMessage = null;
    
    try {
      final authResponse = await _authApiService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      
      // Save token and user data
      await _tokenStorage.saveToken(authResponse.token);
      await _tokenStorage.saveUser(authResponse.user);
      
      // Update Dio client with token
      _updateDioToken(authResponse.token);
      
      user = authResponse.user;
      errorMessage = null;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      errorMessage = errorMsg;
      user = null;
    } finally {
      isLoading = false;
    }
  }
  
  @action
  Future<void> login({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    
    try {
      final authResponse = await _authApiService.login(
        email: email,
        password: password,
      );
      
      // Save token and user data
      await _tokenStorage.saveToken(authResponse.token);
      await _tokenStorage.saveUser(authResponse.user);
      
      // Update Dio client with token
      _updateDioToken(authResponse.token);
      
      user = authResponse.user;
      errorMessage = null;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      errorMessage = errorMsg;
      user = null;
    } finally {
      isLoading = false;
    }
  }
  
  @action
  Future<void> logout() async {
    isLoading = true;
    
    try {
      await _authApiService.logout();
    } catch (e) {
      // Even if logout fails on server, clear local token
    } finally {
      // Clear token from storage
      await _tokenStorage.deleteToken();
      
      // Remove token from Dio client
      _updateDioToken(null);
      
      user = null;
      errorMessage = null;
      isLoading = false;
    }
  }
  
  @action
  Future<void> initialize() async {
    isLoading = true;
    _isInitialized = false;
    
    try {
      final token = await _tokenStorage.getToken();
      final storedUser = await _tokenStorage.getUser();
      
      if (token != null && token.isNotEmpty && storedUser != null) {
        // Restore authentication state
        _updateDioToken(token);
        user = storedUser;
        errorMessage = null;
      } else {
        // Clear any partial data
        if (token != null) await _tokenStorage.deleteToken();
        user = null;
        errorMessage = null;
      }
    } catch (e) {
      // On error, clear everything
      user = null;
      errorMessage = null;
    } finally {
      isLoading = false;
      _isInitialized = true;
    }
  }
  
  /// Update Dio client with authentication token
  void _updateDioToken(String? token) {
    final dio = DioClient.instance.dio;
    if (token != null) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      dio.options.headers.remove('Authorization');
    }
  }
}

