import 'package:dartz/dartz.dart';
import 'package:flutter_lms/core/error/failures.dart';
import 'package:flutter_lms/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_lms/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_lms/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late SignInWithEmail usecase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    usecase = SignInWithEmail(mockAuthRepository);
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

  test('should return UserEntity when sign in is successful', () async {
    // arrange
    when(() => mockAuthRepository.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),).thenAnswer((_) async => const Right(tUser));

    // act
    final result = await usecase(email: tEmail, password: tPassword);

    // assert
    expect(result, const Right(tUser));
    verify(() => mockAuthRepository.signInWithEmail(
          email: tEmail,
          password: tPassword,
        ),).called(1);
    verifyNoMoreInteractions(mockAuthRepository);
  });

  test('should return ValidationFailure when email is invalid', () async {
    // act
    final result = await usecase(email: 'invalid-email', password: tPassword);

    // assert
    expect(result, const Left(ValidationFailure('Invalid email address')));
    verifyZeroInteractions(mockAuthRepository);
  });

  test('should return ValidationFailure when password is too short', () async {
    // act
    final result = await usecase(email: tEmail, password: '12345');

    // assert
    expect(
      result,
      const Left(ValidationFailure('Password must be at least 6 characters')),
    );
    verifyZeroInteractions(mockAuthRepository);
  });

  test('should return AuthFailure when sign in fails', () async {
    // arrange
    when(() => mockAuthRepository.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),).thenAnswer(
      (_) async => const Left(AuthFailure('Invalid credentials')),
    );

    // act
    final result = await usecase(email: tEmail, password: tPassword);

    // assert
    expect(result, const Left(AuthFailure('Invalid credentials')));
    verify(() => mockAuthRepository.signInWithEmail(
          email: tEmail,
          password: tPassword,
        ),).called(1);
  });
}
