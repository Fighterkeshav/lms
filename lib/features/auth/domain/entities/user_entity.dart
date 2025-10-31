import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {

  const UserEntity({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.role,
    required this.createdAt,
    this.lastLoginAt,
    required this.emailVerified,
  });
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String role;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool emailVerified;

  bool get isAdmin => role == 'admin';
  bool get isInstructor => role == 'instructor';
  bool get isLearner => role == 'learner';

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        photoUrl,
        role,
        createdAt,
        lastLoginAt,
        emailVerified,
      ];
}
