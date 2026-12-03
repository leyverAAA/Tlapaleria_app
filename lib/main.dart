import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_provider.dart';
import 'features/cart/cart_provider.dart';
import 'features/catalog/product_provider.dart';
import 'features/sales/sales_provider.dart';
import 'features/shell/navigation_controller.dart';
import 'firebase_options.dart';
import 'models/app_user.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  final AppUser? initialUser;
  final AuthProvider? authProvider;
  final ProductProvider? productProvider;
  final SalesProvider? salesProvider;

  const MyApp({
    super.key,
    this.initialRoute = AppRoutes.splash,
    this.initialUser,
    this.authProvider,
    this.productProvider,
    this.salesProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => authProvider ?? AuthProvider(initialUser: initialUser),
        ),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => productProvider ?? ProductProvider()
            ..loadProducts(),
        ),
        ChangeNotifierProvider<SalesProvider>(
          create: (_) => salesProvider ?? SalesProvider()
            ..loadSales(),
        ),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => NavigationController()),
      ],
      child: MaterialApp(
        title: 'Tlapalería App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        initialRoute: initialRoute,
        onGenerateInitialRoutes: AppRoutes.onGenerateInitialRoutes,
        routes: AppRoutes.routes,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        onUnknownRoute: AppRoutes.onUnknownRoute,
      ),
    );
  }
}
