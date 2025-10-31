import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:flutter_lms/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_lms/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:flutter_lms/features/auth/domain/usecases/sign_out.dart';
import 'package:flutter_lms/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:flutter_lms/core/constants/app_constants.dart';

part 'auth_bloc.freezed.dart';
part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {

  AuthBloc({
    required this.signInWithEmail,
    required this.signUpWithEmail,
    required this.signOut,
    required this.firebaseAuth,
    required this.firestore,
  }) : super(const AuthState.initial()) {
    on<AuthEvent>((event, emit) async {
      await event.when(
        checkAuthStatus: () => _onCheckAuthStatus(emit),
        signInWithEmailRequested: (email, password) =>
            _onSignInWithEmail(emit, email, password),
        signUpWithEmailRequested: (email, password, displayName, role) =>
            _onSignUpWithEmail(emit, email, password, displayName, role),
        signOutRequested: () => _onSignOut(emit),
      );
    });
  }
  final SignInWithEmail signInWithEmail;
  final SignUpWithEmail signUpWithEmail;
  final SignOut signOut;
  final firebase_auth.FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  Future<void> _onCheckAuthStatus(Emitter<AuthState> emit) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user != null) {
        print('🔍 Checking auth status for user: ${user.uid}');
        print('📧 User email: ${user.email}');
        
        // Add a small delay to ensure Firestore is ready
        await Future.delayed(const Duration(milliseconds: 500));
        
        // Fetch user data from Firestore to get the correct role
        final userDoc = await firestore
            .collection(AppConstants.usersCollection)
            .doc(user.uid)
            .get();

        print('📄 Document exists: ${userDoc.exists}');
        
        if (userDoc.exists) {
          final data = userDoc.data();
          print('📊 Document data: $data');
          
          if (data != null) {
            final role = data['role'] as String? ?? 'learner';
            
            print('✅ User found in Firestore');
            print('👤 Display Name: ${data['displayName']}');
            print('🎭 Role: $role');
            
            emit(AuthState.authenticated(
              UserEntity(
                id: user.uid,
                email: data['email'] as String? ?? user.email ?? '',
                displayName: data['displayName'] as String? ?? user.displayName ?? 'User',
                photoUrl: data['photoUrl'] as String? ?? user.photoURL,
                role: role,
                createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
                emailVerified: user.emailVerified,
              ),
            ));
          } else {
            print('⚠️ Document data is null');
            emit(AuthState.authenticated(
              UserEntity(
                id: user.uid,
                email: user.email ?? '',
                displayName: user.displayName ?? 'User',
                photoUrl: user.photoURL,
                role: 'learner',
                createdAt: DateTime.now(),
                emailVerified: user.emailVerified,
              ),
            ));
          }
        } else {
          print('⚠️ User document not found in Firestore');
          print('📝 Collection: ${AppConstants.usersCollection}');
          print('🆔 Document ID: ${user.uid}');
          
          // User exists in Auth but not in Firestore
          emit(AuthState.authenticated(
            UserEntity(
              id: user.uid,
              email: user.email ?? '',
              displayName: user.displayName ?? 'User',
              photoUrl: user.photoURL,
              role: 'learner', // Default to learner
              createdAt: DateTime.now(),
              emailVerified: user.emailVerified,
            ),
          ));
        }
      } else {
        print('❌ No user logged in');
        emit(const AuthState.unauthenticated());
      }
    } catch (e, stackTrace) {
      print('❌ Error checking auth status: $e');
      print('📚 Stack trace: $stackTrace');
      
      // On error, try to use Firebase Auth user data
      final user = firebaseAuth.currentUser;
      if (user != null) {
        print('⚠️ Using fallback authentication');
        emit(AuthState.authenticated(
          UserEntity(
            id: user.uid,
            email: user.email ?? '',
            displayName: user.displayName ?? 'User',
            photoUrl: user.photoURL,
            role: 'learner', // Default fallback
            createdAt: DateTime.now(),
            emailVerified: user.emailVerified,
          ),
        ));
      } else {
        emit(const AuthState.unauthenticated());
      }
    }
  }

  Future<void> _onSignInWithEmail(
    Emitter<AuthState> emit,
    String email,
    String password,
  ) async {
    emit(const AuthState.loading());

    final result = await signInWithEmail(email: email, password: password);

    result.fold(
      (failure) => emit(AuthState.error(failure.message)),
      (user) => emit(AuthState.authenticated(user)),
    );
  }



  Future<void> _onSignUpWithEmail(
    Emitter<AuthState> emit,
    String email,
    String password,
    String displayName,
    String role,
  ) async {
    emit(const AuthState.loading());

    final result = await signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
      role: role,
    );

    result.fold(
      (failure) => emit(AuthState.error(failure.message)),
      (user) => emit(AuthState.authenticated(user)),
    );
  }

  Future<void> _onSignOut(Emitter<AuthState> emit) async {
    emit(const AuthState.loading());

    final result = await signOut();

    result.fold(
      (failure) => emit(AuthState.error(failure.message)),
      (_) => emit(const AuthState.unauthenticated()),
    );
  }
}
