import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:economizabr/domain/repositories/auth_repository.dart';
import 'package:economizabr/domain/usecases/auth/sign_in_with_email.dart';
import 'package:economizabr/domain/usecases/auth/sign_up_with_email.dart';
import 'package:economizabr/domain/usecases/auth/sign_out.dart';
import 'package:economizabr/presentation/pages/auth/login_page.dart';
import 'package:economizabr/presentation/providers/auth_providers.dart';
import 'package:economizabr/presentation/providers/repository_providers.dart';

@GenerateMocks([AuthRepository])
import 'login_page_test.mocks.dart';

void main() {
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
  });

  /// Helper to wrap LoginPage in the necessary providers and MaterialApp.
  /// We override the authRepositoryProvider so the entire provider chain
  /// (use cases, AuthNotifier) resolves without Firebase or network calls.
  Widget buildLoginPage() {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepository),
      ],
      child: const MaterialApp(
        home: LoginPage(),
      ),
    );
  }

  group('LoginPage', () {
    testWidgets('renders email and password fields', (tester) async {
      await tester.pumpWidget(buildLoginPage());
      await tester.pumpAndSettle();

      // There should be at least two TextFormField widgets (email + password)
      expect(find.byType(TextFormField), findsAtLeast(2));
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Senha'), findsOneWidget);
    });

    testWidgets('renders login button with correct label', (tester) async {
      await tester.pumpWidget(buildLoginPage());
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ElevatedButton, 'Entrar'), findsOneWidget);
    });

    testWidgets('renders register link', (tester) async {
      await tester.pumpWidget(buildLoginPage());
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(TextButton, 'Nao tem conta? Cadastre-se'),
        findsOneWidget,
      );
    });

    testWidgets('renders Google sign-in button', (tester) async {
      await tester.pumpWidget(buildLoginPage());
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(OutlinedButton, 'Continuar com Google'),
        findsOneWidget,
      );
    });

    testWidgets('renders app name title', (tester) async {
      await tester.pumpWidget(buildLoginPage());
      await tester.pumpAndSettle();

      expect(find.text('EconomizaBR'), findsOneWidget);
    });

    testWidgets('renders app tagline', (tester) async {
      await tester.pumpWidget(buildLoginPage());
      await tester.pumpAndSettle();

      expect(
        find.text('Seu analista inteligente de supermercado'),
        findsOneWidget,
      );
    });

    testWidgets('renders shopping cart icon', (tester) async {
      await tester.pumpWidget(buildLoginPage());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.shopping_cart), findsOneWidget);
    });
  });
}
