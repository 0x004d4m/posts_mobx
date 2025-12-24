import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';
import '../stores/posts_store.dart';
import '../../../core/utils/debouncer.dart';
import '../../auth/stores/auth_store.dart';
import 'widgets/post_card.dart';
import 'widgets/loading_view.dart';
import 'widgets/error_view.dart';
import 'widgets/empty_view.dart';

/// Main posts page
/// Displays search bar, posts list, and load more button
class PostsPage extends StatefulWidget {
  const PostsPage({super.key});
  
  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(delay: const Duration(milliseconds: 500));
  
  @override
  void initState() {
    super.initState();
    final postsStore = context.read<PostsStore>();
    // Load initial posts
    postsStore.load();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }
  
  void _onSearchChanged(String query) {
    // Debounce search to avoid too many API calls
    _debouncer.call(() {
      final postsStore = context.read<PostsStore>();
      postsStore.search(query);
    });
  }
  
  void _onLoadMore() {
    final postsStore = context.read<PostsStore>();
    postsStore.loadMore().catchError((error) {
      // Show snackbar for load more errors (non-blocking)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load more posts: ${error.toString()}'),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () => postsStore.loadMore(),
            ),
          ),
        );
      }
    });
  }
  
  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthStore>().logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final postsStore = context.watch<PostsStore>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search posts...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, child) {
                    return value.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              postsStore.load();
                            },
                          )
                        : const SizedBox.shrink();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          // Posts list
          Expanded(
            child: Observer(
              builder: (_) {
                if (postsStore.isLoading) {
                  return const LoadingView();
                }
                
                if (postsStore.hasError) {
                  return ErrorView(
                    message: postsStore.errorMessage ?? 'Unknown error',
                    onRetry: () => postsStore.retry(),
                  );
                }
                
                if (postsStore.isEmpty) {
                  return EmptyView(searchQuery: postsStore.currentSearchQuery);
                }
                
                return Column(
                  children: [
                    // Posts list
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async {
                          if (postsStore.currentSearchQuery != null) {
                            await postsStore.search(postsStore.currentSearchQuery!);
                          } else {
                            await postsStore.load();
                          }
                        },
                        child: ListView.builder(
                          itemCount: postsStore.posts.length,
                          itemBuilder: (context, index) {
                            return PostCard(post: postsStore.posts[index]);
                          },
                        ),
                      ),
                    ),
                    // Load more button
                    if (postsStore.hasMore)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: postsStore.isLoadingMore ? null : _onLoadMore,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: postsStore.isLoadingMore
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : const Text('Load More'),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

