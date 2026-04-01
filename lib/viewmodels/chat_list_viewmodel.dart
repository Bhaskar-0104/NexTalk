import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../models/chat_model.dart';
import '../services/firestore_service.dart';
import '../core/providers/service_providers.dart';

// ── Chat List Provider (Stream) ────────────────────────────────────────────

final chatListStreamProvider = StreamProvider<List<ChatModel>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.watch(firestoreServiceProvider).getChatListStream(uid);
});

// ── Online Users Provider (Stream) ────────────────────────────────────────

final onlineUsersStreamProvider = StreamProvider<List<UserModel>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.watch(firestoreServiceProvider).getOnlineUsersStream(uid);
});

// ── All Users Provider (for new chat) ─────────────────────────────────────

final allUsersStreamProvider = StreamProvider<List<UserModel>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.watch(firestoreServiceProvider).getAllUsersStream(uid);
});

// ── Other User Provider ────────────────────────────────────────────────────

final otherUserProvider =
    StreamProvider.family<UserModel?, String>((ref, uid) {
  return ref.watch(firestoreServiceProvider).userStream(uid);
});

// ── Chat List ViewModel State ──────────────────────────────────────────────

class ChatListState {
  final bool isLoading;
  final String? error;

  const ChatListState({this.isLoading = false, this.error});

  ChatListState copyWith({bool? isLoading, String? error}) =>
      ChatListState(
        isLoading: isLoading ?? this.isLoading,
        error: error ?? this.error,
      );
}

// ── Chat List ViewModel ────────────────────────────────────────────────────

class ChatListViewModel extends StateNotifier<ChatListState> {
  final FirestoreService _firestore;
  final String _myUid;

  ChatListViewModel(this._firestore, this._myUid)
      : super(const ChatListState());

  Future<String> startChat(String otherUid) async {
    state = state.copyWith(isLoading: true);
    final chat = await _firestore.getOrCreateChat(_myUid, otherUid);
    state = state.copyWith(isLoading: false);
    return chat.chatId;
  }
}

final chatListViewModelProvider =
    StateNotifierProvider<ChatListViewModel, ChatListState>((ref) {
  final uid = ref.watch(currentUidProvider) ?? '';
  return ChatListViewModel(ref.watch(firestoreServiceProvider), uid);
});
