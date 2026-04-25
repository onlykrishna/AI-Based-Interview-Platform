import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String? fullName;
  final String? profilePicture;
  final String? phone;
  final String? experience;
  final String? bio;
  final String? resumeUrl;
  final List<String>? skills;
  final String role; // 'user' or 'admin'
  final bool isProfileComplete;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? preferences;

  UserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.profilePicture,
    this.phone,
    this.experience,
    this.bio,
    this.resumeUrl,
    this.skills,
    this.role = 'user',
    this.isProfileComplete = false,
    required this.createdAt,
    required this.updatedAt,
    this.preferences,
  });

  // Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'profilePicture': profilePicture,
      'phone': phone,
      'experience': experience,
      'bio': bio,
      'resumeUrl': resumeUrl,
      'skills': skills,
      'role': role,
      'isProfileComplete': isProfileComplete,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'preferences':
          preferences ??
          {'theme': 'dark', 'language': 'en', 'notifications': true},
    };
  }

  // Create from Firestore document
  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      email: map['email'] ?? '',
      fullName: map['fullName'],
      profilePicture: map['profilePicture'],
      phone: map['phone'],
      experience: map['experience'],
      bio: map['bio'],
      resumeUrl: map['resumeUrl'],
      skills: map['skills'] != null ? List<String>.from(map['skills']) : null,
      role: map['role'] ?? 'user',
      isProfileComplete: map['isProfileComplete'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      preferences: map['preferences'],
    );
  }

  // Copy with
  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? profilePicture,
    String? phone,
    String? experience,
    String? bio,
    String? resumeUrl,
    List<String>? skills,
    String? role,
    bool? isProfileComplete,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? preferences,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      profilePicture: profilePicture ?? this.profilePicture,
      phone: phone ?? this.phone,
      experience: experience ?? this.experience,
      bio: bio ?? this.bio,
      resumeUrl: resumeUrl ?? this.resumeUrl,
      skills: skills ?? this.skills,
      role: role ?? this.role,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      preferences: preferences ?? this.preferences,
    );
  }
}
