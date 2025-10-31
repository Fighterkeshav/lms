import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter_lms/core/error/failures.dart';
import 'package:flutter_lms/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_lms/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:flutter_lms/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:flutter_lms/features/auth/domain/usecases/sign_out.dart';
import 'package:flutter_lms/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSignInWithEmail extends Mock implements SignInWithEmail {}

class MockSignInWithGoogle extends Mock implements SignInWithGoogle {}

class MockSignUpWithEmail extends Mock implements SignUpWithEmail {}

class MockSignOut extends Mock implements SignOut {}

class MockFirebaseAuth extends Mock implements firebase_auth.FirebaseAuth {}

void main() {
  late AuthBloc authBloc;
  late MockSignInWithEmail mockSignInWithEmail;
  late MockSignInWithGoogle mockSignInWithGoogle;
  late MockSignUpWithEmail mockSignUpWithEmail;
  late MockSignOut mockSignOut;
  late MockFirebaseAuth mockFirebaseAuth;

  setUp(() {
    mockSignInWithEmail = MockSignInWithEmail();
    mockSignInWithGoogle = MockSignInWithGoogle();
    mockSignUpWithEmail = MockSignUpWithEmail();
    mockSignOut = MockSignOut();
    mockFirebaseAuth = MockFirebaseAuth();

    when(() => mockFirebaseAuth.currentUser).thenReturn(null);

    authBloc = AuthBloc(
      signInWithEmail: mockSignInWithEmail,
      signInWithGoogle: mockSignInWithGoogle,
      signUpWithEmail: mockSignUpWithEmail,
      signOut: mockSignOut,
      firebaseAuth: mockFirebaseAuth,
    );
  });

  tearDown(() {
    authBloc.close();
  });

  const tEmail = 'test@example.com';
  const tPassword = 'password123';
  const tUser = UserEntity(
    id: '1',
    email: tEmail,
    displayName: 'Test User',
    role: 'learner',
    createdAt: null,
    emailVerified: true,
  );

  test('initial state should be AuthState.initial', () {
    expect(authBloc.state, const AuthState.initial());
  });

  group('signInWithEmailRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [loading, authenticated] when sign in is successful',
      build: () {
        when(() => mockSignInWithEmail(
              email: any(named: 'email'),
              password: any(named: 'password'),
            ),).thenAnswer((_) async => const Right(tUser));
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const AuthEvent.signInWithEmailRequested(
          email: tEmail,
          password: tPassword,
        ),
      ),
      expect: () => [
        const AuthState.loading(),
        const AuthState.authenticated(tUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [loading, error] when sign in fails',
      build: () {
        when(() => mockSignInWithEmail(
              email: any(named: 'email'),
              password: any(named: 'password'),
            ),).thenAnswer(
          (_) async => const Left(AuthFailure('Invalid credentials')),
        );
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const AuthEvent.signInWithEmailRequested(
          email: tEmail,
          password: tPassword,
        ),
      ),
      expect: () => [
        const AuthState.loading(),
        const AuthState.error('Invalid credentials'),
      ],
    );
  });

  group('signOutRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [loading, unauthenticated] when sign out is successful',
      build: () {
        when(() => mockSignOut()).thenAnswer((_) async => const Right(null));
        return authBloc;
      },
      act: (bloc) => bloc.add(const AuthEvent.signOutRequested()),
      expect: () => [
        const AuthState.loading(),
        const AuthState.unauthenticated(),
      ],
    );
  });
}
