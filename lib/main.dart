import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';
import 'features/posts/stores/posts_store.dart';
import 'features/posts/ui/posts_page.dart';
import 'features/auth/stores/auth_store.dart';
import 'features/auth/ui/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(
          create: (_) => AuthStore()..initialize(),
        ),
        Provider(
          create: (_) => PostsStore(),
        ),
      ],
      child: MaterialApp(
        title: 'Posts Demo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

/// Wrapper widget that handles authentication routing
/// Shows login page if unauthenticated, posts page if authenticated
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  
  @override
  Widget build(BuildContext context) {
    final authStore = context.read<AuthStore>();
    
    return Observer(
      builder: (_) {
        if (authStore.isLoading || !authStore.isInitialized) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        if (authStore.isAuthenticated) {
          return const PostsPage();
        }
        
        // Unauthenticated
        return const LoginPage();
      },
    );
  }
}

