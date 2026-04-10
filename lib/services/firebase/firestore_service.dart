import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get usersCollection => _firestore.collection('users');
  CollectionReference get resumesCollection => _firestore.collection('resumes');
  CollectionReference get interviewsCollection =>
      _firestore.collection('interviews');
  CollectionReference get reportsCollection => _firestore.collection('reports');

  // ===== USER OPERATIONS =====

  Future<void> createUser(String userId, Map<String, dynamic> userData) async {
    try {
      await usersCollection.doc(userId).set({
        ...userData,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw FirestoreException('Error creating user: $e');
    }
  }

  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await usersCollection.doc(userId).get();
      if (!doc.exists) return null;
      return UserModel.fromMap(userId, doc.data() as Map<String, dynamic>);
    } catch (e) {
      throw FirestoreException('Error fetching user: $e');
    }
  }

  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      await usersCollection.doc(userId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw FirestoreException('Error updating user: $e');
    }
  }

  // ===== RESUME OPERATIONS =====

  Future<String> saveResume(
    String userId,
    Map<String, dynamic> resumeData,
  ) async {
    try {
      final docRef = await resumesCollection.add({
        'userId': userId,
        ...resumeData,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw FirestoreException('Error saving resume: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getUserResumes(String userId) async {
    try {
      final snapshot = await resumesCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    } catch (e) {
      throw FirestoreException('Error fetching resumes: $e');
    }
  }

  Future<void> deleteResume(String resumeId) async {
    try {
      await resumesCollection.doc(resumeId).delete();
    } catch (e) {
      throw FirestoreException('Error deleting resume: $e');
    }
  }

  // ===== INTERVIEW OPERATIONS =====

  Future<String> createInterview(
    String userId,
    Map<String, dynamic> interviewData,
  ) async {
    try {
      final docRef = await interviewsCollection.add({
        'userId': userId,
        'status': 'scheduled',
        ...interviewData,
        'createdAt': FieldValue.serverTimestamp(),
        'startedAt': null,
        'completedAt': null,
      });
      return docRef.id;
    } catch (e) {
      throw FirestoreException('Error creating interview: $e');
    }
  }

  Future<Map<String, dynamic>?> getInterview(String interviewId) async {
    try {
      final doc = await interviewsCollection.doc(interviewId).get();
      if (!doc.exists) return null;
      return doc.data() as Map<String, dynamic>;
    } catch (e) {
      throw FirestoreException('Error fetching interview: $e');
    }
  }

  Future<void> updateInterviewStatus(String interviewId, String status) async {
    try {
      final updates = {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (status == 'started') {
        updates['startedAt'] = FieldValue.serverTimestamp();
      } else if (status == 'completed') {
        updates['completedAt'] = FieldValue.serverTimestamp();
      }

      await interviewsCollection.doc(interviewId).update(updates);
    } catch (e) {
      throw FirestoreException('Error updating interview: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getUserInterviews(String userId) async {
    try {
      final snapshot = await interviewsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    } catch (e) {
      throw FirestoreException('Error fetching interviews: $e');
    }
  }

  // ===== RESPONSE OPERATIONS =====

  Future<void> saveResponse(
    String interviewId,
    Map<String, dynamic> responseData,
  ) async {
    try {
      await interviewsCollection.doc(interviewId).collection('responses').add({
        ...responseData,
        'savedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw FirestoreException('Error saving response: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getInterviewResponses(
    String interviewId,
  ) async {
    try {
      final snapshot = await interviewsCollection
          .doc(interviewId)
          .collection('responses')
          .orderBy('questionNumber', descending: false)
          .get();
      return snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    } catch (e) {
      throw FirestoreException('Error fetching responses: $e');
    }
  }

  // ===== REPORT OPERATIONS =====

  Future<void> saveReport(
    String interviewId,
    Map<String, dynamic> reportData,
  ) async {
    try {
      await reportsCollection.doc(interviewId).set({
        ...reportData,
        'generatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw FirestoreException('Error saving report: $e');
    }
  }

  Future<Map<String, dynamic>?> getReport(String reportId) async {
    try {
      final doc = await reportsCollection.doc(reportId).get();
      if (!doc.exists) return null;
      return doc.data() as Map<String, dynamic>;
    } catch (e) {
      throw FirestoreException('Error fetching report: $e');
    }
  }
}

class FirestoreException implements Exception {
  final String message;
  FirestoreException(this.message);

  @override
  String toString() => message;
}
