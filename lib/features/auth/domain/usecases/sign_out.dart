import 'package:dartz/dartz.dart';

import 'package:flutter_lms/core/error/failures.dart';
import 'package:flutter_lms/features/auth/domain/repositories/auth_repository.dart';

class SignOut {

  SignOut(this.repository);
  final AuthRepository repository;

  Future<Either<Failure, void>> call() async {
    return await repository.signOut();
  }
}
