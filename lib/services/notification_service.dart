// Firebase Cloud Messaging - Push notification
import 'package:firebase_messaging/firebase_messaging.dart';
// Flutter foundation - kIsWeb, kDebugMode гэх мэт
import 'package:flutter/foundation.dart';
// Flutter Local Notifications - Local notification харуулах
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// NotificationService class - Push notification сервис
// Static methods - Instance үүсгэхгүйгээр дуудах
class NotificationService {
  // Firebase Messaging instance (nullable)
  static FirebaseMessaging? _messaging;
  // Local notifications plugin (final = утга нэг л удаа өгөгдөнө)
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  // Эхлүүлсэн эсэх (private)
  static bool _isInitialized = false;

  // Android notification channel (const = compile-time constant)
  // Channel - Android дээр notification-уудыг ангилах
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel', // Channel ID
    'Чухал мэдэгдлүүд', // Channel нэр
    description: 'Энэ суваг нь чухал мэдэгдлүүдэд ашиглагдана', // Тайлбар
    importance: Importance.high, // Чухал түвшин
  );

  // initialize() - Notification сервисийг эхлүүлэх
  static Future<void> initialize() async {
    // Web дээр ажиллахгүй (service worker тохируулаагүй)
    if (kIsWeb) {
      // Debug mode дээр л хэвлэх
      if (kDebugMode) {
        print('FCM skipped on web (service worker not configured)');
      }
      _isInitialized = false; // Эхлүүлээгүй гэж тэмдэглэх
      return; // Буцах
    }

    try {
      // Firebase Messaging instance авах
      _messaging = FirebaseMessaging.instance;

      // Local notifications эхлүүлэх
      await _initLocalNotifications();

      // Notification permission авах
      NotificationSettings settings = await _messaging!.requestPermission(
        alert: true, // Alert permission
        announcement: false, // Announcement permission
        badge: true, // Badge permission
        carPlay: false, // CarPlay permission
        criticalAlert: false, // Critical alert permission
        provisional: false, // Provisional permission
        sound: true, // Sound permission
      );

      // Debug mode дээр permission status хэвлэх
      if (kDebugMode) {
        print('User granted permission: ${settings.authorizationStatus}');
      }

      // FCM Token авах
      try {
        String? token = await _messaging!.getToken();
        // Debug mode дээр token хэвлэх
        if (kDebugMode) {
          print('FCM Token: $token');
        }
      } catch (e) {
        // Token авахад алдаа гарвал хэвлэх
        if (kDebugMode) {
          print('FCM Token авахад алдаа: $e');
        }
      }

      // Foreground дээр message ирэхэд сонсох
      FirebaseMessaging.onMessage.listen((message) {
        // Debug mode дээр message мэдээлэл хэвлэх
        if (kDebugMode) {
          print('Got a message whilst in the foreground!');
          print('Message data: ${message.data}');
        }

        // Notification байвал local notification харуулах
        if (message.notification != null) {
          showLocalNotification(
            title: message.notification!.title ?? 'Мэдэгдэл', // Title эсвэл default
            body: message.notification!.body ?? '', // Body эсвэл хоосон
          );
        }
      });

      // App background дээр байхад notification дарахад сонсох
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        // Debug mode дээр message мэдээлэл хэвлэх
        if (kDebugMode) {
          print('Message clicked!');
          print('Message data: ${message.data}');
        }
      });

      // Эхлүүлсэн гэж тэмдэглэх
      _isInitialized = true;
    } catch (e) {
      // Алдаа гарвал debug mode дээр хэвлэх
      if (kDebugMode) {
        print('Notification initialization error: $e');
      }
      // Эхлүүлээгүй гэж тэмдэглэх
      _isInitialized = false;
    }
  }

  // _initLocalNotifications() - Local notifications эхлүүлэх
  // Private method (_ prefix)
  static Future<void> _initLocalNotifications() async {
    // Android тохиргоо (launcher icon ашиглах)
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS тохиргоо (Darwin = iOS/macOS)
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true, // Alert permission авах
          requestBadgePermission: true, // Badge permission авах
          requestSoundPermission: true, // Sound permission авах
        );

    // Platform-аас хамаарч тохиргоо сонгох
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings, // Android тохиргоо
      iOS: iosSettings, // iOS тохиргоо
    );

    // Local notifications эхлүүлэх
    await _localNotifications.initialize(
      initSettings, // Тохиргоо
      // Notification дарахад дуудагдах callback
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Debug mode дээр payload хэвлэх
        if (kDebugMode) {
          print('Notification clicked: ${response.payload}');
        }
      },
    );

    // Android дээр notification channel үүсгэх
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel); // Channel үүсгэх (null check: ?.)
  }

  // showLocalNotification() - Local notification харуулах
  // [title] - Notification-ийн гарчиг (required)
  // [body] - Notification-ийн текст (required)
  // [payload] - Нэмэлт мэдээлэл (optional)
  static Future<void> showLocalNotification({
    required String title, // Required parameter
    required String body, // Required parameter
    String? payload, // Optional parameter
  }) async {
    // Web дээр ажиллахгүй
    if (kIsWeb) return;

    // Android notification тохиргоо
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'high_importance_channel', // Channel ID
          'Чухал мэдэгдлүүд', // Channel нэр
          channelDescription: 'Энэ суваг нь чухал мэдэгдлүүдэд ашиглагдана', // Тайлбар
          importance: Importance.high, // Чухал түвшин
          priority: Priority.high, // Өндөр түвшин
          icon: '@mipmap/ic_launcher', // Icon
        );

    // iOS notification тохиргоо
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true, // Alert харуулах
      presentBadge: true, // Badge харуулах
      presentSound: true, // Дуу тоглуулах
    );

    // Platform-аас хамаарч тохиргоо
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails, // Android тохиргоо
      iOS: iosDetails, // iOS тохиргоо
    );

    // Local notification харуулах
    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000), // Unique ID (timestamp % 100000)
      title, // Гарчиг
      body, // Текст
      notificationDetails, // Тохиргоо
      payload: payload, // Нэмэлт мэдээлэл
    );
  }

  // getToken() - FCM Token авах
  static Future<String?> getToken() async {
    // Web дээр эсвэл messaging эхлүүлээгүй бол
    if (kIsWeb || _messaging == null) {
      return 'Web дээр FCM дэмжигдэхгүй'; // Мессеж буцаах
    }
    try {
      // FCM Token авах
      return await _messaging!.getToken();
    } catch (e) {
      // Алдаа гарвал debug mode дээр хэвлэх
      if (kDebugMode) {
        print('Error getting FCM token: $e');
      }
      return null; // null буцаах
    }
  }

  // subscribeToTopic() - Topic-д бүртгүүлэх
  // [topic] - Topic нэр
  static Future<void> subscribeToTopic(String topic) async {
    // Web дээр эсвэл messaging эхлүүлээгүй бол
    if (kIsWeb || _messaging == null) {
      // Debug mode дээр хэвлэх
      if (kDebugMode) {
        print('Topic subscription is not supported on web');
      }
      return; // Буцах
    }
    try {
      // Topic-д бүртгүүлэх
      await _messaging!.subscribeToTopic(topic);
      // Debug mode дээр хэвлэх
      if (kDebugMode) {
        print('Subscribed to topic: $topic');
      }
    } catch (e) {
      // Алдаа гарвал debug mode дээр хэвлэх
      if (kDebugMode) {
        print('Error subscribing to topic: $e');
      }
    }
  }

  // unsubscribeFromTopic() - Topic-аас бүртгэлээс гаргах
  // [topic] - Topic нэр
  static Future<void> unsubscribeFromTopic(String topic) async {
    // Web дээр эсвэл messaging эхлүүлээгүй бол
    if (kIsWeb || _messaging == null) {
      // Debug mode дээр хэвлэх
      if (kDebugMode) {
        print('Topic unsubscription is not supported on web');
      }
      return; // Буцах
    }
    try {
      // Topic-аас бүртгэлээс гаргах
      await _messaging!.unsubscribeFromTopic(topic);
      // Debug mode дээр хэвлэх
      if (kDebugMode) {
        print('Unsubscribed from topic: $topic');
      }
    } catch (e) {
      // Алдаа гарвал debug mode дээр хэвлэх
      if (kDebugMode) {
        print('Error unsubscribing from topic: $e');
      }
    }
  }

  // isInitialized getter - Эхлүүлсэн эсэхийг авах
  static bool get isInitialized => _isInitialized;
}
