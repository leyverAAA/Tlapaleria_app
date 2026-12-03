// Utilidad de documentación: genera capturas de la interfaz actual.
// Ejecutar desde la raíz del proyecto:
//   flutter test --update-goldens tool/capture_screens_test.dart
//
// No forma parte de la suite de CI. Las imágenes se generan con los widgets
// reales y datos de demostración; deben reemplazarse por capturas de un
// dispositivo cuando se valide el APK.

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tlapaleria_app/core/routes/app_routes.dart';
import 'package:tlapaleria_app/main.dart';
import 'package:tlapaleria_app/models/app_user.dart';

Future<void> _loadFonts() async {
  final outfit = FontLoader('Outfit')
    ..addFont(rootBundle.load('assets/fonts/Outfit-Variable.ttf'));
  final inter = FontLoader('Inter')
    ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
  await Future.wait([outfit.load(), inter.load()]);
}

Future<void> _capture(WidgetTester tester, String name) async {
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

Future<void> _start(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFonts();
  });

  testWidgets('Capturas de las pantallas principales', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    const demoUser = AppUser(
      uid: 'demo-user',
      email: 'demo@tlapaleria.test',
      name: 'Demo',
      role: UserRole.employee,
    );

    // Splash
    await tester.pumpWidget(const MyApp(initialRoute: AppRoutes.splash));
    await tester.pump();
    await _capture(tester, 'splash');

    // Inicio de sesión
    await _start(tester, const MyApp(initialRoute: AppRoutes.auth));
    await _capture(tester, 'auth');

    // Inicio / POS
    await _start(
      tester,
      const MyApp(initialRoute: AppRoutes.home, initialUser: demoUser),
    );
    await _capture(tester, 'home');

    // Catálogo
    await tester.tap(find.text('Nueva venta'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await _capture(tester, 'catalogo');

    // Detalle
    await tester.tap(find.text('Martillo'));
    await tester.pumpAndSettle();
    await _capture(tester, 'detalle');

    // Venta actual
    await tester.tap(find.text('Agregar a la venta'));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.shopping_cart));
    await tester.pumpAndSettle();
    await _capture(tester, 'venta');

    // Confirmación de cobro
    await tester.tap(find.text('Cobrar venta'));
    await tester.pumpAndSettle();
    await _capture(tester, 'cobro');

    // Perfil
    await _start(
      tester,
      const MyApp(initialRoute: AppRoutes.profile, initialUser: demoUser),
    );
    await _capture(tester, 'perfil');

    // Formulario de producto (admin)
    await _start(
      tester,
      const MyApp(initialRoute: AppRoutes.home, initialUser: demoUser),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed(AppRoutes.productForm);
    await tester.pumpAndSettle();
    await _capture(tester, 'admin-producto');
  });
}
