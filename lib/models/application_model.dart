import 'package:cloud_firestore/cloud_firestore.dart';

class ApplicationModel {
  final String id;
  final String userId;
  final String jobId;
  final String status; // 'pending', 'shortlisted', 'interview_scheduled', 'rejected', 'completed'
  final DateTime appliedAt;
  final DateTime? interviewDate;
  final String? interviewId;

  ApplicationModel({
    required this.id,
    required this.userId,
    required this.jobId,
    required this.status,
    required this.appliedAt,
    this.interviewDate,
    this.interviewId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'jobId': jobId,
      'status': status,
      'appliedAt': appliedAt,
      'interviewDate': interviewDate,
      'interviewId': interviewId,
    };
  }

  factory ApplicationModel.fromMap(String id, Map<String, dynamic> map) {
    return ApplicationModel(
      id: id,
      userId: map['userId'] ?? '',
      jobId: map['jobId'] ?? '',
      status: map['status'] ?? 'pending',
      appliedAt: (map['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      interviewDate: (map['interviewDate'] as Timestamp?)?.toDate(),
      interviewId: map['interviewId'],
    );
  }
}
