import 'dart:convert';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../constants/api_constants.dart';
import '../models/user_model.dart';
import 'http_client_service.dart';
import 'storage_service.dart';

const String _kAndroidChannelId = 'vmovexa_high_importance';
const String _kAndroidChannelName = 'VMOVEXA Notifications';
const String _kAndroidChannelDesc = 'Operational alerts, emergencies, work orders, and account updates';

/// Top-level background handler invoked when the app is in background or terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    debugPrint('[FCM Background] ${message.messageId} data=${message.data}');
  } catch (e) {
    debugPrint('[FCM Background] Init error: $e');
  }
}

/// Manages Firebase Cloud Messaging (FCM) on Android & iOS, local foreground banners,
/// token registration (`POST /push/register`), and notification tap navigation.
class PushNotificationService extends GetxService {
  static PushNotificationService get to => Get.find<PushNotificationService>();

  static bool get _isSupportedPlatform => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static const AndroidNotificationChannel _androidChannel = AndroidNotificationChannel(
    _kAndroidChannelId,
    _kAndroidChannelName,
    description: _kAndroidChannelDesc,
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  String? _lastSyncedToken;
  Map<String, dynamic>? _pendingTapPayload;

  /// Initializes local notification channels and FCM listeners on Android & iOS.
  Future<PushNotificationService> init() async {
    if (_initialized || !_isSupportedPlatform) {
      _initialized = true;
      return this;
    }

    try {
      await _initLocalNotifications();
      await _requestPermissions();
      await _configureFcmListeners();
      _initialized = true;
    } catch (e) {
      debugPrint('[PushNotificationService] Init failed: $e');
    }
    return this;
  }

  Future<void> _initLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@drawable/ic_stat_notification');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final rawPayload = response.payload;
        if (rawPayload != null && rawPayload.trim().isNotEmpty) {
          try {
            final decoded = jsonDecode(rawPayload);
            if (decoded is Map) {
              _handleTapPayload(Map<String, dynamic>.from(decoded));
              return;
            }
          } catch (_) {}
        }
        _handleTapPayload(const <String, dynamic>{});
      },
    );

    if (Platform.isAndroid) {
      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(_androidChannel);
    }
  }

  Future<void> _requestPermissions() async {
    try {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (Platform.isAndroid) {
        final androidPlugin =
            _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
      }
      if (Platform.isIOS) {
        await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
    } catch (e) {
      debugPrint('[PushNotificationService] Permission error: $e');
    }
  }

  Future<void> _configureFcmListeners() async {
    // Foreground push -> render heads-up local notification banner
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showForegroundBanner(message);
    });

    // Background -> user tapped system notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleTapPayload(Map<String, dynamic>.from(message.data));
    });

    // Terminated -> capture initial launch notification for post-splash navigation
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _pendingTapPayload = Map<String, dynamic>.from(initialMessage.data);
    }

    // Token rotation -> upsert immediately if user is signed in
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      _lastSyncedToken = null;
      syncTokenIfLoggedIn(overrideToken: newToken);
    });
  }

  Future<void> _showForegroundBanner(RemoteMessage message) async {
    // On iOS, native foreground presentation handles notification payloads (avoids duplicate banners).
    if (Platform.isIOS && message.notification != null) return;

    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString() ?? 'VMOVEXA';
    final body = notification?.body ?? message.data['body']?.toString() ?? message.data['message']?.toString() ?? '';
    if (title.trim().isEmpty && body.trim().isEmpty) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _kAndroidChannelId,
        _kAndroidChannelName,
        channelDescription: _kAndroidChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@drawable/ic_stat_notification',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    final notifId = message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);
    await _localNotifications.show(
      notifId,
      title,
      body,
      details,
      payload: jsonEncode(message.data),
    );
  }

  /// Registers the current FCM token with `POST /push/register` when logged in.
  Future<void> syncTokenIfLoggedIn({String? overrideToken, bool force = false}) async {
    if (!_isSupportedPlatform) return;
    if (!Get.isRegistered<StorageService>() || !StorageService.to.isLoggedIn()) return;
    if (!Get.isRegistered<HttpClientService>()) return;

    try {
      String? token = (overrideToken != null && overrideToken.isNotEmpty) ? overrideToken : null;
      if (token == null) {
        if (Platform.isIOS) {
          final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
          if (apnsToken == null || apnsToken.isEmpty) {
            debugPrint('[PushNotificationService] APNs token not ready yet; will sync on refresh.');
            return;
          }
        }
        token = await FirebaseMessaging.instance.getToken();
      }
      if (token == null || token.trim().isEmpty) return;
      if (!force && _lastSyncedToken == token) return;

      final platform = Platform.isIOS ? 'ios' : 'android';
      final deviceInfo = Platform.isIOS
          ? 'iOS ${Platform.operatingSystemVersion}'
          : 'Android ${Platform.operatingSystemVersion}';

      final res = await HttpClientService.to.post<dynamic>(
        ApiConstants.pushRegister,
        body: {
          'token': token.trim(),
          'platform': platform,
          'deviceInfo': deviceInfo,
        },
        requiresAuth: true,
      );

      if (res.success) {
        _lastSyncedToken = token;
        debugPrint('[PushNotificationService] $platform FCM token registered.');
      }
    } catch (e) {
      debugPrint('[PushNotificationService] Token sync failed: $e');
    }
  }

  /// Clears cached token state and deletes local FCM instance token on logout.
  Future<void> clearTokenOnLogout() async {
    _lastSyncedToken = null;
    _pendingTapPayload = null;
    if (!_isSupportedPlatform) return;
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      debugPrint('[PushNotificationService] deleteToken error: $e');
    }
  }

  /// Triggers navigation if the app was cold-launched by tapping a push notification.
  void consumePendingNavigation() {
    final pending = _pendingTapPayload;
    if (pending == null) return;
    _pendingTapPayload = null;
    _handleTapPayload(pending);
  }

  void _handleTapPayload(Map<String, dynamic> data) {
    if (!Get.isRegistered<StorageService>() || !StorageService.to.isLoggedIn()) return;
    final user = StorageService.to.getUser();
    final target = _resolveTargetRoute(data, user);
    if (target == null) return;

    if (Get.currentRoute == target.route && target.arguments == null) return;
    Get.toNamed(target.route, arguments: target.arguments);
  }

  ({String route, dynamic arguments})? _resolveTargetRoute(
    Map<String, dynamic> data,
    UserModel? user,
  ) {
    final actionUrl = (data['action_url'] ?? data['actionUrl'] ?? data['route'] ?? '').toString().trim().toLowerCase();
    final eventKey = (data['event_key'] ?? data['eventKey'] ?? data['type'] ?? data['category'] ?? '').toString().trim().toLowerCase();
    final refId = (data['entityId'] ?? data['entity_id'] ?? data['referenceId'] ?? data['reference_id'] ?? data['id'] ?? '').toString().trim();

    final role = (user?.role ?? '').toUpperCase();
    final isDriver = role.contains('DRIVER');
    final isTech = role.contains('TECH');
    final isAdv = role.contains('ADVERTIS');
    final isGov = role.contains('GOVT') || role.contains('GOVERN');
    final isFin = role.contains('FINANCE');

    // Support ticket notifications (`event_key` = `support_*` or `/help/history`)
    if (eventKey.startsWith('support_') || actionUrl.contains('help/history') || actionUrl.contains('support')) {
      if (isDriver) return (route: Routes.DRIVER_SUPPORT_HISTORY, arguments: null);
      if (isTech) return (route: Routes.TECHNICIAN_SUPPORT_HISTORY, arguments: null);
      if (isAdv) return (route: Routes.ADVERTISER_SUPPORT_HISTORY, arguments: null);
      if (isGov) return (route: Routes.GOV_SUPPORT_HISTORY, arguments: null);
      if (isFin) return (route: Routes.FINANCE_HELP_SUPPORT, arguments: null);
      return (route: Routes.SUPPORT_HISTORY, arguments: null);
    }

    // Work order notifications
    if (eventKey.contains('work_order') || actionUrl.contains('work-order')) {
      if (isTech) {
        if (refId.isNotEmpty) return (route: Routes.TECHNICIAN_WORK_ORDER_DETAILS, arguments: {'workOrderId': refId});
        return (route: Routes.TECHNICIAN_WORK_ORDERS, arguments: null);
      }
      if (isDriver) {
        if (refId.isNotEmpty) return (route: Routes.DRIVER_WORK_ORDER_DETAILS, arguments: {'workOrderId': refId});
        return (route: Routes.DRIVER_WORK_ORDERS, arguments: null);
      }
    }

    // Incident notifications
    if (eventKey.contains('incident') || actionUrl.contains('incident')) {
      if (isDriver) return (route: Routes.DRIVER_INCIDENTS_LIST, arguments: null);
      if (!isAdv && !isGov && !isFin && !isTech) return (route: Routes.FLEET_INCIDENTS, arguments: null);
    }

    // Campaign / emergency notifications
    if (eventKey.contains('emergency') || actionUrl.contains('emergency')) {
      if (isGov && refId.isNotEmpty) return (route: Routes.GOV_EMERGENCY_DETAILS, arguments: {'id': refId});
    }
    if (eventKey.contains('campaign') || actionUrl.contains('campaign')) {
      if (isGov && refId.isNotEmpty) return (route: Routes.GOV_CAMPAIGN_DETAILS, arguments: {'campaignId': refId});
      if (isAdv && refId.isNotEmpty) return (route: Routes.CAMPAIGN_DETAILS, arguments: {'campaignId': refId});
    }

    // Invoice / payment notifications
    if ((eventKey.contains('invoice') || actionUrl.contains('invoice')) && isFin) {
      if (refId.isNotEmpty) return (route: Routes.FINANCE_INVOICE_DETAILS, arguments: {'invoiceId': refId});
      return (route: Routes.FINANCE_INVOICE, arguments: null);
    }

    // Default fallback: active role's notification inbox
    if (isAdv) return (route: Routes.ADVERTISER_NOTIFICATIONS, arguments: null);
    if (isTech) return (route: Routes.ALERT_NOTIFICATION, arguments: null);
    if (isDriver) return (route: Routes.DRIVER_NOTIFICATION, arguments: null);
    if (isFin) return (route: Routes.FINANCE_NOTIFICATIONS, arguments: null);
    return (route: Routes.NOTIFICATIONS_LIST, arguments: null);
  }
}
