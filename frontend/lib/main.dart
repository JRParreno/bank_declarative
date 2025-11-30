import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/bloc_service_locator.dart';
import 'presentation/features/products/screens/products_screen.dart';
import 'presentation/features/application/screens/application_flow_screen.dart';

void main() {
  // Initialize dependency injection
  initServiceLocator();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Bank Application',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}

/// Router configuration
final GoRouter _router = GoRouter(
  initialLocation: '/products',
  routes: [
    GoRoute(
      path: '/products',
      builder: (context, state) => const ProductsScreen(),
    ),
    GoRoute(
      path: '/products/:productId/application',
      builder: (context, state) {
        final productId = state.pathParameters['productId']!;
        final applicationSource =
            state.uri.queryParameters['application_source'];
        final sourceMetadata = state.uri.queryParameters.map(
          (key, value) => MapEntry(key, value),
        );

        return ApplicationFlowScreen(
          productId: productId,
          applicationSource: applicationSource,
          sourceMetadata: sourceMetadata.isEmpty ? null : sourceMetadata,
        );
      },
    ),
  ],
);
