import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../core/providers/service_providers.dart';

// ── State ──────────────────────────────────────────────────────────────────

class AuthState {
  final bool isLoading;
  final String? errorMessage;
  final bool emailSent;

  const AuthState({
    this.isLoading = false,
    this.errorMessage,
    this.emailSent = false,
  });

  AuthState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? emailSent,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      emailSent: emailSent ?? this.emailSent,
    );
  }
}

// ── ViewModel ─────────────────────────────────────────────────────────────

class AuthViewModel extends StateNotifier<AuthState> {
  final AuthService _authService;
  final FirestoreService _firestoreService;
  final StorageService _storageService;

  AuthViewModel(this._authService, this._firestoreService, this._storageService)
      : super(const AuthState());

  void clearError() => state = state.copyWith(clearError: true);

  // ── Sign In ────────────────────────────────────────────────────────────────
  Future<bool> signIn({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authService.signInWithEmailAndPassword(
          email: email, password: password);
      state = state.copyWith(isLoading: false);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapAuthError(e.code),
      );
      return false;
    }
  }

  // ── Register ───────────────────────────────────────────────────────────────
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    File? profilePhoto,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final cred = await _authService.createUserWithEmailAndPassword(
          email: email, password: password);
      final uid = cred.user!.uid;

      String? photoUrl;
      if (profilePhoto != null) {
        photoUrl = await _storageService.uploadProfilePhoto(uid, profilePhoto);
      }

      await _authService.updateDisplayName(name);
      if (photoUrl != null) await _authService.updatePhotoUrl(photoUrl);

      final user = UserModel(
        uid: uid,
        displayName: name,
        email: email,
        photoUrl: photoUrl,
        lastSeen: DateTime.now(),
        createdAt: DateTime.now(),
      );
      await _firestoreService.createUser(user);
      await _authService.sendEmailVerification();

      state = state.copyWith(isLoading: false, emailSent: true);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapAuthError(e.code),
      );
      return false;
    }
  }

  // ── Google Sign-In ─────────────────────────────────────────────────────────
  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final cred = await _authService.signInWithGoogle();
      if (cred == null) {
        state = state.copyWith(isLoading: false);
        return false;
      }

      final user = cred.user!;
      final existingUser = await _firestoreService.getUser(user.uid);

      if (existingUser == null) {
        final newUser = UserModel(
          uid: user.uid,
          displayName: user.displayName ?? 'User',
          email: user.email ?? '',
          photoUrl: user.photoURL,
          lastSeen: DateTime.now(),
          createdAt: DateTime.now(),
        );
        await _firestoreService.createUser(newUser);
      }

      state = state.copyWith(isLoading: false);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapAuthError(e.code),
      );
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  // ── Forgot Password ────────────────────────────────────────────────────────
  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authService.sendPasswordResetEmail(email);
      state = state.copyWith(isLoading: false, emailSent: true);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapAuthError(e.code),
      );
      return false;
    }
  }

  // ── Resend Verification ────────────────────────────────────────────────────
  Future<void> resendVerificationEmail() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authService.sendEmailVerification();
      state = state.copyWith(isLoading: false, emailSent: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // ── Check Email Verified ───────────────────────────────────────────────────
  Future<bool> checkEmailVerified() async {
    return await _authService.isEmailVerified();
  }

  // ── Sign Out ───────────────────────────────────────────────────────────────
  Future<void> signOut(String uid) async {
    try {
      await _firestoreService.setOnlineStatus(uid, false);
    } catch (_) {}
    await _authService.signOut();
  }

  // ── Error Mapping ──────────────────────────────────────────────────────────
  String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email already in use.';
      case 'weak-password':
        return 'Password is too weak (min 8 chars).';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'network-request-failed':
        return 'Check your internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}

// ── Provider ───────────────────────────────────────────────────────────────

final authViewModelProvider =
    StateNotifierProvider<AuthViewModel, AuthState>((ref) {
  return AuthViewModel(
    ref.watch(authServiceProvider),
    ref.watch(firestoreServiceProvider),
    ref.watch(storageServiceProvider),
  );
});
