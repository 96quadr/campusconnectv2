import 'package:cloud_firestore/cloud_firestore.dart';

class AnnouncementModel {
  final String id;
  final String title;
  final String content;
  final String category;
  final String postedBy;
  final DateTime postedAt;
  final bool isImportant;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.postedBy,
    required this.postedAt,
    this.isImportant = false,
  });

  factory AnnouncementModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return AnnouncementModel(
      id: doc.id,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      category: data['category'] ?? 'General',
      postedBy: data['postedBy'] ?? 'Admin',
      postedAt: (data['postedAt'] as Timestamp).toDate(),
      isImportant: data['isImportant'] ?? false,
    );
  }

  get timestamp => null;
}