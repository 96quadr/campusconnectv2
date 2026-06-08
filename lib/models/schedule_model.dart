import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ScheduleItem {
  final String id;
  final String userId;
  final String title;
  final String type;
  final String? venue;
  final String? description;
  final DateTime startTime;
  final DateTime? endTime;
  final DateTime createdAt;

  ScheduleItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.type,
    this.venue,
    this.description,
    required this.startTime,
    this.endTime,
    required this.createdAt,
  });

  factory ScheduleItem.fromMap(Map<String, dynamic> map, String id) {
    return ScheduleItem(
      id: id,
      userId: map['userId'],
      title: map['title'],
      type: map['type'],
      venue: map['venue'],
      description: map['description'],
      startTime: (map['startTime'] as Timestamp).toDate(),
      endTime: map['endTime'] != null
          ? (map['endTime'] as Timestamp).toDate()
          : null,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'type': type,
      'venue': venue,
      'description': description,
      'startTime': startTime,
      'endTime': endTime,
      'createdAt': createdAt,
    };
  }

  Color get typeColor {
    switch (type) {
      case 'lecture': return Colors.blue;
      case 'exam': return Colors.red;
      case 'assignment': return Colors.orange;
      case 'deadline': return Colors.purple;
      default: return Colors.grey;
    }
  }

  String get typeDisplay {
    switch (type) {
      case 'lecture': return "Lecture";
      case 'exam': return "Examination";
      case 'assignment': return "Assignment";
      case 'deadline': return "Deadline";
      default: return "Other";
    }
  }
}