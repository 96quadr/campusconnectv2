import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final String studentId;
  final String? profileImage;
  final DateTime createdAt;
  final bool isAdmin;
  final bool isStaff;
  final String? role;

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.studentId,
    this.profileImage,
    required this.createdAt,
    this.isAdmin = false,
    this.isStaff = false,
    this.role,
  });

  // FIXED: Properly checks admin or staff status
  bool get canCreateContent => isAdmin == true || isStaff == true || role == 'admin' || role == 'staff';

  // For Firestore DocumentSnapshot
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      studentId: data['studentId'] ?? '',
      profileImage: data['profileImage'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isAdmin: data['isAdmin'] == true,
      isStaff: data['isStaff'] == true,
      role: data['role'],
    );
  }

  // For Map data (used by AuthService)
  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      studentId: data['studentId'] ?? '',
      profileImage: data['profileImage'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isAdmin: data['isAdmin'] == true,
      isStaff: data['isStaff'] == true,
      role: data['role'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'fullName': fullName,
      'studentId': studentId,
      'profileImage': profileImage,
      'createdAt': Timestamp.fromDate(createdAt),
      'isAdmin': isAdmin,
      'isStaff': isStaff,
      'role': role,
    };
  }
}