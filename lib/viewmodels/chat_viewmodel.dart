import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/message_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../core/providers/service_providers.dart';

// ── Messages Stream ────────────────────────────────────────────────────────

final messagesStreamProvider =
    StreamProvider.family<List<MessageModel>, String>((ref, chatId) {
  return ref.watch(firestoreServiceProvider).getMessagesStream(chatId);
});

// ── Chat ViewModel ─────────────────────────────────────────────────────────

class ChatState {
  final bool isSending;
  final String? error;

  const ChatState({this.isSending = false, this.error});

  ChatState copyWith({bool? isSending, String? error}) =>
      ChatState(isSending: isSending ?? this.isSending, error: error);
}

class ChatViewModel extends StateNotifier<ChatState> {
  final FirestoreService _firestore;
  final StorageService _storage;
  final String _chatId;
  final String _myUid;
  final String _otherUid;
  final _uuid = const Uuid();

  ChatViewModel({
    required FirestoreService firestore,
    required StorageService storage,
    required String chatId,
    required String myUid,
    required String otherUid,
  })  : _firestore = firestore,
        _storage = storage,
        _chatId = chatId,
        _myUid = myUid,
        _otherUid = otherUid,
        super(const ChatState());

  // ── Send Text Message ──────────────────────────────────────────────────────
  Future<void> sendTextMessage(String text) async {
    if (text.trim().isEmpty) return;
    state = state.copyWith(isSending: true);

    try {
      final msg = MessageModel(
        messageId: _uuid.v4(),
        senderId: _myUid,
        text: text.trim(),
        type: MessageType.text,
        timestamp: DateTime.now(),
        readBy: [_myUid],
        status: MessageStatus.sent,
      );

      await _firestore.sendMessage(_chatId, msg);
      await _firestore.updateChatLastMessage(
        chatId: _chatId,
        message: text.trim(),
        senderId: _myUid,
        receiverId: _otherUid,
      );
    } catch (e) {
      // ignore: avoid_print
      print('❌ sendTextMessage error: $e');
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isSending: false);
    }
  }

  // ── Send Image Message ─────────────────────────────────────────────────────
  Future<void> sendImageMessage(File imageFile) async {
    state = state.copyWith(isSending: true);
    try {
      final messageId = _uuid.v4();
      final imageUrl = await _storage.uploadChatImage(_chatId, messageId, imageFile);

      final msg = MessageModel(
        messageId: messageId,
        senderId: _myUid,
        imageUrl: imageUrl,
        type: MessageType.image,
        timestamp: DateTime.now(),
        readBy: [_myUid],
        status: MessageStatus.sent,
      );

      await _firestore.sendMessage(_chatId, msg);
      await _firestore.updateChatLastMessage(
        chatId: _chatId,
        message: '📷 Photo',
        senderId: _myUid,
        receiverId: _otherUid,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isSending: false);
    }
  }

  // ── Mark Seen ──────────────────────────────────────────────────────────────
  Future<void> markAsSeen() async {
    await _firestore.markMessagesAsSeen(_chatId, _myUid);
    await _firestore.resetUnreadCount(_chatId, _myUid);
  }
}

// ── Provider Family ────────────────────────────────────────────────────────

final chatViewModelProvider = StateNotifierProvider.family<ChatViewModel,
    ChatState, Map<String, String>>((ref, params) {
  return ChatViewModel(
    firestore: ref.watch(firestoreServiceProvider),
    storage: ref.watch(storageServiceProvider),
    chatId: params['chatId']!,
    myUid: params['myUid']!,
    otherUid: params['otherUid']!,
  );
});
