import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/i_provider.dart';
import 'providers/order_provider.dart';
import 'providers/service_management_provider.dart';
import 'providers/DashboardProvider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'api/api_service.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

/// Background FCM handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('📩 Background message received: ${message.notification?.title}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initializationSettings = InitializationSettings(android: androidInit);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // Request permission for iOS
  if (!kIsWeb && Platform.isIOS) {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // Listen to foreground messages
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;
    if (notification != null && android != null) {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title ?? 'New Notification',
        notification.body ?? '',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'laundry_channel',
            'Laundry Notifications',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
      );
    }
  });

  // 🔥 Fetch FCM token
  String? token;
  if (kIsWeb) {
    token = await FirebaseMessaging.instance.getToken(
      vapidKey:
      "BF4baYSTl5TvVU_xpjmI5lvjX2hKLDsJaN89JYoY7hCatr4nZKxHTSE45-YbqkyDGVVPzQs85vwc5VRESUhe4PY",
    );
  } else {
    token = await FirebaseMessaging.instance.getToken();
  }

  if (token != null) await ApiService.updateFcmToken(token);

  final prefs = await SharedPreferences.getInstance();
  final loggedIn = prefs.getBool('isLoggedIn') ?? false;
  runApp(MyApp(sessionLoggedIn: loggedIn));
}

class MyApp extends StatelessWidget {
  final bool sessionLoggedIn;
  const MyApp({super.key, required this.sessionLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UiProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ServiceManagementProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: Consumer<UiProvider>(
        builder: (context, uiProvider, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Laundry Admin',
            theme: ThemeData(primarySwatch: Colors.teal),
            home: Stack(
              children: [
                sessionLoggedIn ? const HomeScreen() : const LoginScreen(),

                // ---------------------------
                // Global Loader Overlay
                // ---------------------------
                if (uiProvider.isLoading)
                  Container(
                    color: Colors.black45,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(color: Colors.white),
                          const SizedBox(height: 12),
                          Text(
                            uiProvider.message ?? "Please wait...",
                            style: const TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ---------------------------
                // Popup toast (top)
                // ---------------------------
                if (uiProvider.popupMessage != null)
                  Positioned(
                    top: 28,
                    left: 16,
                    right: 16,
                    child: SafeArea(
                      child: AnimatedOpacity(
                        opacity: uiProvider.popupMessage != null ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 250),
                        child: Material(
                          elevation: 6,
                          borderRadius: BorderRadius.circular(10),
                          color: uiProvider.popupColor ?? Colors.black87,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Expanded(
                                  child: Text(
                                    uiProvider.popupMessage ?? '',
                                    style: const TextStyle(color: Colors.white, fontSize: 15),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => uiProvider.hidePopup(),
                                  icon: const Icon(Icons.close, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
