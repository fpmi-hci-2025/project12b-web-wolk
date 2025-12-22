import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yazich_ok/domain/managers/auth_manager.dart';
import 'package:yazich_ok/data/models/user.dart';
import 'package:yazich_ok/presentation/auth/cubit/auth_cubit.dart';
import 'package:yazich_ok/presentation/auth/cubit/auth_state.dart';

class MockAuthManager extends Mock implements AuthManager {}

void main() {
  group('AuthCubit', () {
    late AuthManager authManager;
    late User testUser;

    setUp(() {
      authManager = MockAuthManager();
      testUser = const User(
        id: '1',
        email: 'test@example.com',
        displayName: 'Test User',
      );
    });

    test('initial state is AuthInitial', () {
      when(() => authManager.isAuthenticated()).thenAnswer((_) async => false);
      final cubit = AuthCubit(authManager);
      expect(cubit.state, isA<AuthInitial>());
    });

    blocTest<AuthCubit, AuthState>(
      'emits [AuthUnauthenticated] when user is not authenticated on init',
      build: () {
        when(() => authManager.isAuthenticated()).thenAnswer((_) async => false);
        return AuthCubit(authManager);
      },
      wait: const Duration(milliseconds: 100),
      expect: () => [
        const AuthUnauthenticated(),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits [AuthAuthenticated] when user is already authenticated on init',
      build: () {
        when(() => authManager.isAuthenticated()).thenAnswer((_) async => true);
        when(() => authManager.getCurrentUser()).thenAnswer((_) async => testUser);
        return AuthCubit(authManager);
      },
      wait: const Duration(milliseconds: 100),
      expect: () => [
        AuthAuthenticated(testUser),
      ],
    );



    blocTest<AuthCubit, AuthState>(
      'checkSession checks authentication status',
      build: () {
        when(() => authManager.isAuthenticated()).thenAnswer((_) async => true);
        when(() => authManager.getCurrentUser()).thenAnswer((_) async => testUser);
        return AuthCubit(authManager);
      },
      act: (cubit) => cubit.checkSession(),
      verify: (_) {
        verify(() => authManager.isAuthenticated()).called(greaterThan(1));
      },
    );
  });
}
