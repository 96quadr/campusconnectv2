import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ScheduleItem {
  final String id;
  final String userId;
  final String title;
  final String type;
  final String? courseCode;
  final String? lecturer;
  final String? venue;
  final DateTime startTime;
  final DateTime? endTime;
  final String? description;
  final bool isRecurring;
  final List<int>? recurringDays;
  final DateTime createdAt;
  final String? syncSource;

  ScheduleItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.type,
    this.courseCode,
    this.lecturer,
    this.venue,
    required this.startTime,
    this.endTime,
    this.description,
    this.isRecurring = false,
    this.recurringDays,
    required this.createdAt,
    this.syncSource,
  });

  factory ScheduleItem.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ScheduleItem(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      type: data['type'] ?? 'lecture',
      courseCode: data['courseCode'],
      lecturer: data['lecturer'],
      venue: data['venue'],
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: data['endTime'] != null ? (data['endTime'] as Timestamp).toDate() : null,
      description: data['description'],
      isRecurring: data['isRecurring'] ?? false,
      recurringDays: data['recurringDays'] != null ? List<int>.from(data['recurringDays']) : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      syncSource: data['syncSource'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'type': type,
      'courseCode': courseCode,
      'lecturer': lecturer,
      'venue': venue,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': endTime != null ? Timestamp.fromDate(endTime!) : null,
      'description': description,
      'isRecurring': isRecurring,
      'recurringDays': recurringDays,
      'createdAt': Timestamp.fromDate(createdAt),
      'syncSource': syncSource,
    };
  }

  String get typeDisplay {
    switch (type) {
      case 'exam':
        return 'Examination';
      case 'assignment':
        return 'Assignment Due';
      case 'deadline':
        return 'Deadline';
      case 'lecture':
      default:
        return 'Lecture';
    }
  }

  Color get typeColor {
    switch (type) {
      case 'exam':
        return Colors.red;
      case 'assignment':
        return Colors.orange;
      case 'deadline':
        return Colors.purple;
      case 'lecture':
      default:
        return Colors.blue;
    }
  }

  static Object? fromMap(Map<String, dynamic> data, String id) {}
}