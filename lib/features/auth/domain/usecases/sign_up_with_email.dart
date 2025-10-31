import 'package:dartz/dartz.dart';

import 'package:flutter_lms/core/error/failures.dart';
import 'package:flutter_lms/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_lms/features/auth/domain/repositories/auth_repository.dart';

class SignUpWithEmail {

  SignUpWithEmail(this.repository);
  final AuthRepository repository;

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
    required String displayName,
    required String role,
  }) async {
    if (email.isEmpty || !email.contains('@')) {
      return const Left(ValidationFailure('Invalid email address'));
    }

    if (password.isEmpty || password.length < 6) {
      return const Left(
        ValidationFailure('Password must be at least 6 characters'),
      );
    }

    if (displayName.isEmpty || displayName.length < 2) {
      return const Left(
        ValidationFailure('Display name must be at least 2 characters'),
      );
    }

    return await repository.signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
      role: role,
    );
  }
}
