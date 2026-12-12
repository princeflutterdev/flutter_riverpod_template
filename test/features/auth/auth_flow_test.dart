import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_riverpod_template/core/storage/token_storage.dart';
import 'package:flutter_riverpod_template/features/auth/data/auth_repository.dart';
import 'package:flutter_riverpod_template/features/auth/domain/auth_user.dart';
import 'package:flutter_riverpod_template/features/auth/presentation/auth_state_provider.dart';
import 'package:flutter_riverpod_template/features/auth/presentation/login_screen.dart';
import 'package:flutter_riverpod_template/features/home/data/home_repository.dart';
import 'package:flutter_riverpod_template/features/home/domain/item_model.dart';
import 'package:flutter_riverpod_template/features/home/presentation/home_screen.dart';
import 'package:flutter_riverpod_template/main.dart';

class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({this.initialUser})
      : _currentUser = initialUser,
        super(Dio(), const TokenStorage(FlutterSecureStorage()));

  final AuthUser? initialUser;
  AuthUser? _currentUser;

  @override
  Future<AuthUser?> restoreSession() async => _currentUser;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    _currentUser = AuthUser(
      id: 'test-user-1',
      email: email,
      name: 'Test User',
    );
    return _currentUser!;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }
}

class FakeHomeRepository extends HomeRepository {
  FakeHomeRepository() : super(Dio());

  @override
  Future<List<ItemModel>> fetchItems({int limit = 20}) async {
    return const [
      ItemModel(
        id: '1',
        title: 'Sample Item',
        subtitle: 'Loaded from fake repository',
      ),
    ];
  }

  @override
  Future<void> toggleItem(String id, {required bool isCompleted}) async {}
}

void main() {
  group('Auth flow', () {
    test('ProviderContainer restores null when unauthenticated', () async {
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );
      addTearDown(container.dispose);

      final user = await container.read(authControllerProvider.future);
      expect(user, isNull);
    });

    testWidgets(
      'redirects to LoginScreen, logs in to HomeScreen, and logs out',
      (tester) async {
        final fakeAuthRepo = FakeAuthRepository();
        final container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(fakeAuthRepo),
            homeRepositoryProvider.overrideWithValue(FakeHomeRepository()),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MyApp(),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Initial unauthenticated state redirects to LoginScreen.
        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);

        // 2. Successful login updates authControllerProvider and navigates to HomeScreen.
        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'test@example.com',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'password123',
        );
        await tester.tap(find.byKey(const Key('login_submit_button')));
        await tester.pumpAndSettle();

        expect(container.read(authControllerProvider).value?.email,
            'test@example.com');
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.text('Hello, Test User'), findsOneWidget);

        // 3. Logout clears user state and returns to LoginScreen.
        await tester.tap(find.byKey(const Key('logout_button')));
        await tester.pumpAndSettle();

        expect(container.read(authControllerProvider).value, isNull);
        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
      },
    );
  });
}
