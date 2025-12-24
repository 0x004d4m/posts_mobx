import 'package:mobx/mobx.dart';
import '../../../core/config/app_config.dart';
import '../models/post.dart';
import '../services/posts_api_service.dart';

part 'posts_store.g.dart';

/// MobX store for managing posts state and business logic
/// 
/// Responsibilities:
/// - Load initial posts
/// - Handle search with query
/// - Load more posts (pagination)
/// - Handle errors and retry
class PostsStore = _PostsStore with _$PostsStore;

abstract class _PostsStore with Store {
  final PostsApiService _apiService;
  
  _PostsStore({PostsApiService? apiService})
      : _apiService = apiService ?? PostsApiService();
  
  // Observable state
  @observable
  ObservableList<Post> posts = ObservableList<Post>();
  
  @observable
  bool isLoading = false;
  
  @observable
  bool isLoadingMore = false;
  
  @observable
  String? errorMessage;
  
  @observable
  String? currentSearchQuery;
  
  @observable
  bool hasMore = false;
  
  @observable
  int _currentPage = 1;
  
  // Computed properties
  @computed
  bool get isEmpty => posts.isEmpty && !isLoading && errorMessage == null;
  
  @computed
  bool get hasError => errorMessage != null;
  
  // Actions
  @action
  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    _currentPage = 1;
    currentSearchQuery = null;
    posts.clear();
    
    try {
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
      );
      
      posts = ObservableList.of(response.posts);
      hasMore = response.hasMore;
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
      posts.clear();
      hasMore = false;
    } finally {
      isLoading = false;
    }
  }
  
  @action
  Future<void> search(String query) async {
    // If query is empty, just load normally
    if (query.trim().isEmpty) {
      await load();
      return;
    }
    
    isLoading = true;
    errorMessage = null;
    _currentPage = 1;
    currentSearchQuery = query.trim();
    posts.clear();
    
    try {
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
        search: currentSearchQuery,
      );
      
      posts = ObservableList.of(response.posts);
      hasMore = response.hasMore;
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
      posts.clear();
      hasMore = false;
    } finally {
      isLoading = false;
    }
  }
  
  @action
  Future<void> loadMore() async {
    // Don't load if already loading more or no more pages
    if (isLoadingMore || !hasMore || isLoading) return;
    
    isLoadingMore = true;
    
    try {
      _currentPage++;
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
        search: currentSearchQuery,
      );
      
      // Append new posts to existing list
      posts.addAll(response.posts);
      hasMore = response.hasMore;
    } catch (e) {
      // On error, revert page and re-throw to allow UI to show snackbar
      _currentPage--;
      rethrow;
    } finally {
      isLoadingMore = false;
    }
  }
  
  @action
  Future<void> retry() async {
    if (currentSearchQuery != null) {
      await search(currentSearchQuery!);
    } else {
      await load();
    }
  }
}

