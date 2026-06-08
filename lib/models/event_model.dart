import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final String imageUrl;
  final int maxAttendees;
  final List<String> attendees;
  final String category;
  final String organizer;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.startDate,
    required this.endDate,
    this.imageUrl = '',
    this.maxAttendees = 0,
    this.attendees = const [],
    required this.category,
    required this.organizer,
  });

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      imageUrl: data['imageUrl'] ?? '',
      maxAttendees: data['maxAttendees'] ?? 0,
      attendees: List<String>.from(data['attendees'] ?? []),
      category: data['category'] ?? 'General',
      organizer: data['organizer'] ?? 'Campus Office',
    );
  }

  bool get isFull => maxAttendees > 0 && attendees.length >= maxAttendees;
  bool get isUpcoming => startDate.isAfter(DateTime.now());

  get dateTime => null;
}