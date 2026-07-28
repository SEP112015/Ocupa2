import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ocupa2_app/app/app.dart';

void main() {
  testWidgets('La aplicación Ocupa2 inicia correctamente', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: Ocupa2App()));

    await tester.pumpAndSettle();

    expect(find.text('Ocupa2'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
