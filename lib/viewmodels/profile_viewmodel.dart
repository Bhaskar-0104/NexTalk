import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../core/providers/service_providers.dart';

// ── Current User Profile Stream ────────────────────────────────────────────

final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.watch(firestoreServiceProvider).userStream(uid);
});

// ── Profile ViewModel ──────────────────────────────────────────────────────

class ProfileState {
  final bool isLoading;
  final bool isSaved;
  final String? error;

  const ProfileState({this.isLoading = false, this.isSaved = false, this.error});

  ProfileState copyWith({bool? isLoading, bool? isSaved, String? error}) =>
      ProfileState(
        isLoading: isLoading ?? this.isLoading,
        isSaved: isSaved ?? this.isSaved,
        error: error,
      );
}

class ProfileViewModel extends StateNotifier<ProfileState> {
  final FirestoreService _firestore;
  final StorageService _storage;
  final AuthService _auth;

  ProfileViewModel(this._firestore, this._storage, this._auth)
      : super(const ProfileState());

  Future<bool> updateProfile({
    required String uid,
    required String displayName,
    required String status,
    File? newPhoto,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      String? photoUrl;
      if (newPhoto != null) {
        photoUrl = await _storage.uploadProfilePhoto(uid, newPhoto);
        await _auth.updatePhotoUrl(photoUrl);
      }
      await _auth.updateDisplayName(displayName);
      await _firestore.updateUser(uid, {
        'displayName': displayName,
        'status': status,
        if (photoUrl != null) 'photoUrl': photoUrl,
      });
      state = state.copyWith(isLoading: false, isSaved: true);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final profileViewModelProvider =
    StateNotifierProvider<ProfileViewModel, ProfileState>((ref) {
  return ProfileViewModel(
    ref.watch(firestoreServiceProvider),
    ref.watch(storageServiceProvider),
    ref.watch(authServiceProvider),
  );
});
