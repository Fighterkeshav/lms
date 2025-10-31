part of 'auth_bloc.dart';

@freezed
class AuthEvent with _$AuthEvent {
  const factory AuthEvent.checkAuthStatus() = _CheckAuthStatus;
  const factory AuthEvent.signInWithEmailRequested({
    required String email,
    required String password,
  }) = _SignInWithEmailRequested;
  const factory AuthEvent.signUpWithEmailRequested({
    required String email,
    required String password,
    required String displayName,
    required String role,
  }) = _SignUpWithEmailRequested;
  const factory AuthEvent.signOutRequested() = _SignOutRequested;
}
