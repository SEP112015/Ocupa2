import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ocupa2_app/features/auth/presentation/screens/login_screen.dart';

void main() {
  testWidgets('La pantalla de login carga correctamente', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );

    expect(find.text('Bienvenido a Ocupa2'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
