import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:economizabr/domain/entities/user.dart';
import 'package:economizabr/presentation/pages/home/home_page.dart';
import 'package:economizabr/presentation/providers/auth_providers.dart';

void main() {
  const tUser = User(
    id: 'user-1',
    name: 'Joao Silva',
    email: 'joao@example.com',
    city: 'Sao Paulo',
  );

  /// Helper to build the HomePage inside a ProviderScope that overrides the
  /// userProvider to return a fixed User, thereby avoiding any Firebase /
  /// network calls.
  Widget buildHomePage() {
    return ProviderScope(
      overrides: [
        userProvider.overrideWith(
          (ref) async => tUser,
        ),
      ],
      child: const MaterialApp(
        home: HomePage(),
      ),
    );
  }

  group('HomePage', () {
    testWidgets('renders app bar with title', (tester) async {
      await tester.pumpWidget(buildHomePage());
      await tester.pumpAndSettle();

      expect(find.text('EconomizaBR'), findsOneWidget);
    });

    testWidgets('renders welcome card with user name', (tester) async {
      await tester.pumpWidget(buildHomePage());
      await tester.pumpAndSettle();

      expect(find.textContaining('Joao Silva'), findsOneWidget);
    });

    testWidgets('renders user city', (tester) async {
      await tester.pumpWidget(buildHomePage());
      await tester.pumpAndSettle();

      expect(find.text('Sao Paulo'), findsOneWidget);
    });

    testWidgets('renders quick actions section title', (tester) async {
      await tester.pumpWidget(buildHomePage());
      await tester.pumpAndSettle();

      expect(find.text('Acoes Rapidas'), findsOneWidget);
    });

    testWidgets('renders four quick action cards', (tester) async {
      await tester.pumpWidget(buildHomePage());
      await tester.pumpAndSettle();

      expect(find.text('Escanear Preco'), findsOneWidget);
      expect(find.text('Minhas Listas'), findsOneWidget);
      expect(find.text('Historico'), findsOneWidget);
      expect(find.text('Comparar Precos'), findsOneWidget);
    });

    testWidgets('renders profile icon button in app bar', (tester) async {
      await tester.pumpWidget(buildHomePage());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.person), findsOneWidget);
    });
  });
}
