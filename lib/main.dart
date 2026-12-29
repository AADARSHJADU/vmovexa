import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'app/data/services/advertiser_service.dart';
import 'app/data/services/driver_service.dart';
import 'app/data/services/finance_service.dart';
import 'app/data/services/government_service.dart';
import 'app/data/services/push_notification_service.dart';
import 'app/data/services/technician_service.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/app_theme.dart';
import 'app/theme/theme_controller.dart';

import 'app/data/services/storage_service.dart';
import 'app/data/services/http_client_service.dart';
import 'app/data/services/auth_service.dart';
import 'app/data/services/fleet_service.dart';
import 'app/translations/app_translations.dart';
import 'app/translations/services/localization_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e) {
      debugPrint('[Firebase] Initialization skipped/failed: $e');
    }
  }
  await Get.putAsync(() => StorageService().init());
  Get.put(ThemeController());
  Get.put(LocalizationService());
  Get.put(HttpClientService());
  Get.put(AuthService());
  Get.put(FleetService());
  Get.put(TechnicianService());
  Get.put(FinanceService());
  Get.put(AdvertiserService());
  Get.put(DriverService());
  Get.put(GovernmentService());
  await Get.putAsync(() => PushNotificationService().init());
  runApp(const VMovexaApp());
}

class VMovexaApp extends StatelessWidget {
  const VMovexaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    return Obx(
      () => GetMaterialApp(
        title: 'VMOVEXA',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeController.themeMode.value,
        translations: AppTranslations(),
        locale: LocalizationService.currentLocale,
        fallbackLocale: LocalizationService.fallbackLocale,
        initialRoute: AppPages.INITIAL,
        getPages: AppPages.routes,
      ),
    );
  }
}