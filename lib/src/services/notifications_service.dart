import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationsService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;

  /// Initialize notifications
  static Future<void> initialize() async {
    try {
      // Request permissions
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ Notifications authorized');
      } else {
        print('⚠️ Notifications not authorized');
      }

      // Get FCM token
      final token = await _firebaseMessaging.getToken();
      print('📱 FCM Token: $token');

      // TODO: Save token to Supabase profiles.fcm_token

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('📨 Foreground message: ${message.notification?.title}');
        _showNotificationBanner(message);
      });

      // Handle background messages
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('🔔 Message opened: ${message.notification?.title}');
        _handleNotificationTap(message);
      });
    } catch (e) {
      print('❌ Error initializing notifications: $e');
    }
  }

  /// Show notification banner (foreground)
  static void _showNotificationBanner(RemoteMessage message) {
    final notification = message.notification;
    if (notification != null) {
      print('Title: ${notification.title}');
      print('Body: ${notification.body}');
      // TODO: Show local notification or banner
    }
  }

  /// Handle notification tap (background/terminated)
  static void _handleNotificationTap(RemoteMessage message) {
    final data = message.data;
    print('Navigation data: $data');

    // Route based on notification type
    final type = data['type'];
    switch (type) {
      case 'quest_completed':
        // Navigate to quest
        break;
      case 'boss_defeated':
        // Navigate to boss
        break;
      case 'invitation':
        // Navigate to family
        break;
      case 'achievement':
        // Show achievement
        break;
      default:
        break;
    }
  }

  /// Subscribe to topic
  static Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      print('✅ Subscribed to $topic');
    } catch (e) {
      print('❌ Error subscribing to topic: $e');
    }
  }

  /// Unsubscribe from topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      print('✅ Unsubscribed from $topic');
    } catch (e) {
      print('❌ Error unsubscribing: $e');
    }
  }

  /// Subscribe to family notifications
  static Future<void> subscribeToFamily(String familyId) async {
    await subscribeToTopic('family_$familyId');
  }

  /// Unsubscribe from family
  static Future<void> unsubscribeFromFamily(String familyId) async {
    await unsubscribeFromTopic('family_$familyId');
  }

  /// Send test notification
  static Future<void> sendTestNotification({
    required String title,
    required String body,
  }) async {
    try {
      // This would typically be called from your backend
      print('Sending notification: $title - $body');
      // TODO: Call Firebase Cloud Functions to send
    } catch (e) {
      print('❌ Error sending notification: $e');
    }
  }
}
