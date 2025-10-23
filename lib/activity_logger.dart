import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityLogger {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Logs new user registrations
  static Future<void> logUserRegistration({
    required String userId,
    required String username,
    required String email,
  }) async {
    try {
      await _firestore.collection('ActivityLog').add({
        'action': 'New registration: $username ($email)',
        'type': 'user',
        'userId': userId,
        'timestamp': Timestamp.now(),
        'details': {
          'username': username,
          'email': email,
        },
      });
    } catch (e) {
      print('⚠️ Failed to log activity: $e');
      // Fail silently to not disrupt user flow
    }
  }
}