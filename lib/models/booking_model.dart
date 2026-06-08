import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String userId;
  final String resourceName;
  final DateTime bookingDate;
  final String timeSlot;
  final String purpose;
  final String status; // pending, approved, rejected, cancelled
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.resourceName,
    required this.bookingDate,
    required this.timeSlot,
    required this.purpose,
    this.status = 'pending',
    required this.createdAt,
  });

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      resourceName: data['resourceName'] ?? '',
      bookingDate: (data['bookingDate'] as Timestamp).toDate(),
      timeSlot: data['timeSlot'] ?? '',
      purpose: data['purpose'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'resourceName': resourceName,
      'bookingDate': Timestamp.fromDate(bookingDate),
      'timeSlot': timeSlot,
      'purpose': purpose,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class CampusResource {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final List<String> availableTimeSlots;
  final bool isAvailable;

  CampusResource({
    required this.id,
    required this.name,
    required this.description,
    this.imageUrl = '',
    required this.availableTimeSlots,
    this.isAvailable = true,
  });

  factory CampusResource.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return CampusResource(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      availableTimeSlots: List<String>.from(data['availableTimeSlots'] ?? []),
      isAvailable: data['isAvailable'] ?? true,
    );
  }
}