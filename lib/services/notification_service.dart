
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';

// Background notification handler
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
    ) async {
  print('Background notification received');
  print('Message ID: ${message.messageId}');
}

class NotificationService {
  final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  // Initialize Notifications
  Future<void> initializeNotifications() async {
    // Request notification permission
    NotificationSettings settings =
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print(
      'Notification Permission: '
          '${settings.authorizationStatus}',
    );

    // Get FCM Device Token
    String? token = await _messaging.getToken();

    print('FCM Token: $token');

    // Handle foreground notifications
    FirebaseMessaging.onMessage.listen(
          (RemoteMessage message) {
        Get.snackbar(
          message.notification?.title ?? 'New Notification',
          message.notification?.body ?? 'You have a new message',
        );
      },
    );

    // Handle notification tap when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(
          (RemoteMessage message) {
        print('Notification opened: ${message.messageId}');
      },
    );

    // Handle notification that opens terminated app
    RemoteMessage? initialMessage =
    await _messaging.getInitialMessage();

    if (initialMessage != null) {
      print('App opened through notification');
    }
  }
}
