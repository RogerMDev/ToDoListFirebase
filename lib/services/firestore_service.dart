import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  FirestoreService._();

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> _taskCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('tasks');
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> taskStream(String uid) {
    return _taskCollection(uid).orderBy('createdAt', descending: true).snapshots();
  }

  static Future<void> addTask({
    required String uid,
    required String title,
  }) async {
    await _taskCollection(uid).add({
      'title': title,
      'isDone': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> toggleTask({
    required String uid,
    required String taskId,
    required bool isDone,
  }) async {
    await _taskCollection(uid).doc(taskId).update({'isDone': !isDone});
  }

  static Future<void> deleteTask({
    required String uid,
    required String taskId,
  }) async {
    await _taskCollection(uid).doc(taskId).delete();
  }
}

