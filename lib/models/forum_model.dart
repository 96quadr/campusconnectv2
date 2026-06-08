import 'package:cloud_firestore/cloud_firestore.dart';

class ForumChannel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String? departmentId;
  final List<String> moderatorIds;
  final int postCount;
  final DateTime createdAt;
  final String? iconUrl;

  ForumChannel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.departmentId,
    this.moderatorIds = const [],
    this.postCount = 0,
    required this.createdAt,
    this.iconUrl,
  });

  factory ForumChannel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ForumChannel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? 'general',
      departmentId: data['departmentId'],
      moderatorIds: List<String>.from(data['moderatorIds'] ?? []),
      postCount: data['postCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      iconUrl: data['iconUrl'],
    );
  }
}

class ForumPost {
  final String id;
  final String channelId;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime? editedAt;
  final List<String> tags;
  final int replyCount;
  final int reactionCount;
  final bool isPinned;
  final bool isLocked;
  final String? moderationStatus;

  ForumPost({
    required this.id,
    required this.channelId,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.title,
    required this.content,
    required this.createdAt,
    this.editedAt,
    this.tags = const [],
    this.replyCount = 0,
    this.reactionCount = 0,
    this.isPinned = false,
    this.isLocked = false,
    this.moderationStatus = 'approved',
  });

  factory ForumPost.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ForumPost(
      id: doc.id,
      channelId: data['channelId'] ?? '',
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Anonymous',
      authorAvatar: data['authorAvatar'],
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      editedAt: data['editedAt'] != null ? (data['editedAt'] as Timestamp).toDate() : null,
      tags: List<String>.from(data['tags'] ?? []),
      replyCount: data['replyCount'] ?? 0,
      reactionCount: data['reactionCount'] ?? 0,
      isPinned: data['isPinned'] ?? false,
      isLocked: data['isLocked'] ?? false,
      moderationStatus: data['moderationStatus'] ?? 'approved',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'channelId': channelId,
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'title': title,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'editedAt': editedAt != null ? Timestamp.fromDate(editedAt!) : null,
      'tags': tags,
      'replyCount': replyCount,
      'reactionCount': reactionCount,
      'isPinned': isPinned,
      'isLocked': isLocked,
      'moderationStatus': moderationStatus,
    };
  }
}

class ForumReply {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String content;
  final DateTime createdAt;
  final DateTime? editedAt;
  final String? parentReplyId;
  final int reactionCount;
  final String? moderationStatus;

  ForumReply({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.content,
    required this.createdAt,
    this.editedAt,
    this.parentReplyId,
    this.reactionCount = 0,
    this.moderationStatus = 'approved',
  });

  factory ForumReply.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ForumReply(
      id: doc.id,
      postId: data['postId'] ?? '',
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Anonymous',
      authorAvatar: data['authorAvatar'],
      content: data['content'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      editedAt: data['editedAt'] != null ? (data['editedAt'] as Timestamp).toDate() : null,
      parentReplyId: data['parentReplyId'],
      reactionCount: data['reactionCount'] ?? 0,
      moderationStatus: data['moderationStatus'] ?? 'approved',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'editedAt': editedAt != null ? Timestamp.fromDate(editedAt!) : null,
      'parentReplyId': parentReplyId,
      'reactionCount': reactionCount,
      'moderationStatus': moderationStatus,
    };
  }
}