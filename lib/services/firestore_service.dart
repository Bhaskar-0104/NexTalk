import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Collections ────────────────────────────────────────────────────────────
  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _chats =>
      _db.collection('chats');

  // ─────────────────────────────────────────────────────── USERS ───────────

  Future<void> createUser(UserModel user) async {
    await _users.doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!);
  }

  Stream<UserModel?> userStream(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromMap(doc.data()!);
    });
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _users.doc(uid).update(data);
  }

  Future<void> updateFcmToken(String uid, String token) async {
    await _users.doc(uid).update({'fcmToken': token});
  }

  Future<void> setOnlineStatus(String uid, bool isOnline) async {
    await _users.doc(uid).update({
      'isOnline': isOnline,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  /// Fetches all users except current user
  Stream<List<UserModel>> getAllUsersStream(String currentUid) {
    return _users
        .where('uid', isNotEqualTo: currentUid)
        .snapshots()
        .map((snap) => snap.docs.map((d) => UserModel.fromMap(d.data())).toList());
  }

  /// Get only online users
  Stream<List<UserModel>> getOnlineUsersStream(String currentUid) {
    return _users
        .where('uid', isNotEqualTo: currentUid)
        .where('isOnline', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => UserModel.fromMap(d.data())).toList());
  }

  // ─────────────────────────────────────────────────────── CHATS ───────────

  String getChatId(String uid1, String uid2) {
    final sorted = [uid1, uid2]..sort();
    return '${sorted[0]}_${sorted[1]}';
  }

  Future<ChatModel> getOrCreateChat(String myUid, String otherUid) async {
    final chatId = getChatId(myUid, otherUid);
    final doc = await _chats.doc(chatId).get();

    if (doc.exists) {
      return ChatModel.fromMap(doc.data()!);
    }

    final chat = ChatModel(
      chatId: chatId,
      participants: [myUid, otherUid],
      lastMessage: '',
      lastMessageTime: DateTime.now(),
      lastMessageSenderId: myUid,
      unreadCount: {myUid: 0, otherUid: 0},
    );
    await _chats.doc(chatId).set(chat.toMap());
    return chat;
  }

  Stream<List<ChatModel>> getChatListStream(String uid) {
    return _chats
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ChatModel.fromMap(d.data())).toList());
  }

  Future<void> updateChatLastMessage({
    required String chatId,
    required String message,
    required String senderId,
    required String receiverId,
  }) async {
    await _chats.doc(chatId).update({
      'lastMessage': message,
      'lastMessageTime': FieldValue.serverTimestamp(),
      'lastMessageSenderId': senderId,
      'unreadCount.$receiverId': FieldValue.increment(1),
    });
  }

  Future<void> resetUnreadCount(String chatId, String uid) async {
    await _chats.doc(chatId).update({'unreadCount.$uid': 0});
  }

  // ─────────────────────────────────────────────────────── MESSAGES ─────────

  CollectionReference<Map<String, dynamic>> _messages(String chatId) =>
      _chats.doc(chatId).collection('messages');

  Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return _messages(chatId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => MessageModel.fromMap(d.data())).toList());
  }

  Future<void> sendMessage(String chatId, MessageModel message) async {
    await _messages(chatId).doc(message.messageId).set(message.toMap());
  }

  Future<void> markMessagesAsSeen(String chatId, String viewerUid) async {
    final batch = _db.batch();
    // Mark all messages NOT already read by this user
    final unread = await _messages(chatId)
        .where('senderId', isNotEqualTo: viewerUid)
        .get();
    for (final doc in unread.docs) {
      final readBy = List<String>.from(doc.data()['readBy'] as List? ?? []);
      if (!readBy.contains(viewerUid)) {
        batch.update(doc.reference, {
          'readBy': FieldValue.arrayUnion([viewerUid]),
          'status': MessageStatus.seen.name,
        });
      }
    }
    await batch.commit();
  }

  // ─────────────────────────────────────────────────────── SEARCH ───────────

  Future<List<UserModel>> searchUsers(String query, String currentUid) async {
    if (query.isEmpty) return [];
    final snap = await _users
        .where('uid', isNotEqualTo: currentUid)
        .get();
    final allUsers = snap.docs.map((d) => UserModel.fromMap(d.data())).toList();
    final q = query.toLowerCase();
    return allUsers.where((u) =>
        u.displayName.toLowerCase().contains(q) ||
        u.email.toLowerCase().contains(q)).toList();
  }
}
