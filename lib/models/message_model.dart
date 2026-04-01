import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum MessageType { text, image }

enum MessageStatus { sent, delivered, seen }

class MessageModel extends Equatable {
  final String messageId;
  final String senderId;
  final String? text;
  final String? imageUrl;
  final MessageType type;
  final DateTime timestamp;
  final List<String> readBy;
  final MessageStatus status;

  const MessageModel({
    required this.messageId,
    required this.senderId,
    this.text,
    this.imageUrl,
    required this.type,
    required this.timestamp,
    this.readBy = const [],
    this.status = MessageStatus.sent,
  });

  bool get isTextMessage => type == MessageType.text;
  bool get isImageMessage => type == MessageType.image;

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      messageId: map['messageId'] as String,
      senderId: map['senderId'] as String,
      text: map['text'] as String?,
      imageUrl: map['imageUrl'] as String?,
      type: MessageType.values.firstWhere(
        (e) => e.name == (map['type'] as String? ?? 'text'),
        orElse: () => MessageType.text,
      ),
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      readBy: List<String>.from(map['readBy'] as List? ?? []),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == (map['status'] as String? ?? 'sent'),
        orElse: () => MessageStatus.sent,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'text': text,
      'imageUrl': imageUrl,
      'type': type.name,
      'timestamp': Timestamp.fromDate(timestamp),
      'readBy': readBy,
      'status': status.name,
    };
  }

  MessageModel copyWith({
    String? messageId,
    String? senderId,
    String? text,
    String? imageUrl,
    MessageType? type,
    DateTime? timestamp,
    List<String>? readBy,
    MessageStatus? status,
  }) {
    return MessageModel(
      messageId: messageId ?? this.messageId,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      imageUrl: imageUrl ?? this.imageUrl,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      readBy: readBy ?? this.readBy,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        messageId, senderId, text, imageUrl, type, timestamp, readBy, status
      ];
}
