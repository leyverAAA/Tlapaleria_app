import 'package:flutter_test/flutter_test.dart';

import 'package:tlapaleria_app/core/routes/app_routes.dart';
import 'package:tlapaleria_app/main.dart';

void main() {
  testWidgets('el registro público solo permite cuentas de empleado', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp(initialRoute: AppRoutes.auth));

    await tester.tap(find.text('¿No tienes cuenta? Regístrate'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Cuenta de empleado'), findsOneWidget);
    expect(find.text('Administrador'), findsNothing);
  });
}
