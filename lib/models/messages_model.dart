import 'package:cloud_firestore/cloud_firestore.dart';

/// ======================================
///            CONVERSATION MODEL
/// ======================================
class Conversation {
  final String id;
  final List<String> participantIds;
  final Map<String, String> participantNames;
  final Map<String, String?> participantAvatars;
  final String? lastMessageText;
  final String? lastMessageSenderId;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final DateTime createdAt;

  Conversation({
    required this.id,
    required this.participantIds,
    required this.participantNames,
    required this.participantAvatars,
    this.lastMessageText,
    this.lastMessageSenderId,
    this.lastMessageTime,
    this.unreadCount = 0,
    required this.createdAt,
  });

  factory Conversation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Conversation(
      id: doc.id,
      participantIds: List<String>.from(data['participantIds'] ?? []),

      // Participant names and avatars must always be maps
      participantNames:
      Map<String, String>.from(data['participantNames'] ?? {}),
      participantAvatars:
      Map<String, String?>.from(data['participantAvatars'] ?? {}),

      lastMessageText: data['lastMessageText'],
      lastMessageSenderId: data['lastMessageSenderId'],

      lastMessageTime: data['lastMessageTime'] != null
          ? (data['lastMessageTime'] as Timestamp).toDate()
          : null,

      unreadCount: data['unreadCount'] ?? 0,

      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  /// Returns the name of the other participant in the chat
  String getOtherParticipantName(String currentUserId) {
    final otherId =
    participantIds.firstWhere((id) => id != currentUserId, orElse: () => "");
    return participantNames[otherId] ?? "Unknown User";
  }

  /// Returns avatar of the other participant
  String? getOtherParticipantAvatar(String currentUserId) {
    final otherId =
    participantIds.firstWhere((id) => id != currentUserId, orElse: () => "");
    return participantAvatars[otherId];
  }
}

/// ======================================
///               MESSAGE MODEL
/// ======================================
class Message {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String content;
  final DateTime timestamp;
  final bool isRead;
  final String? attachmentUrl;
  final String? attachmentType;
  final DateTime? editedAt;
  final bool isDeleted;

  Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.timestamp,
    this.isRead = false,
    this.attachmentUrl,
    this.attachmentType,
    this.editedAt,
    this.isDeleted = false,
  });

  factory Message.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Message(
      id: doc.id,
      conversationId: data['conversationId'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      content: data['content'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isRead: data['isRead'] ?? false,
      attachmentUrl: data['attachmentUrl'],
      attachmentType: data['attachmentType'],
      editedAt: data['editedAt'] != null
          ? (data['editedAt'] as Timestamp).toDate()
          : null,
      isDeleted: data['isDeleted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'conversationId': conversationId,
      'senderId': senderId,
      'senderName': senderName,
      'content': content,
      'timestamp': Timestamp.fromDate(timestamp),
      'isRead': isRead,
      'attachmentUrl': attachmentUrl,
      'attachmentType': attachmentType,
      'editedAt':
      editedAt != null ? Timestamp.fromDate(editedAt!) : null,
      'isDeleted': isDeleted,
    };
  }
}