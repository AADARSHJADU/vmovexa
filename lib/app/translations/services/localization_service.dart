import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/data/services/auth_service.dart';
import '../../../app/data/services/storage_service.dart';
import '../models/language_model.dart';

class LocalizationService extends GetxService {
  static LocalizationService get to => Get.find<LocalizationService>();

  static const Locale fallbackLocale = Locale('en', 'US');

  final Rx<LanguageModel> currentLanguage = LanguageModel.supportedLanguages.first.obs;

  static Locale get currentLocale {
    if (Get.isRegistered<StorageService>()) {
      final langCode = StorageService.to.getLanguageCode();
      final countryCode = StorageService.to.getCountryCode();
      return Locale(langCode, countryCode);
    }
    return fallbackLocale;
  }

  @override
  void onInit() {
    super.onInit();
    _loadSavedLanguage();
  }

  void _loadSavedLanguage() {
    if (Get.isRegistered<StorageService>()) {
      final langCode = StorageService.to.getLanguageCode();
      final countryCode = StorageService.to.getCountryCode();
      final match = LanguageModel.supportedLanguages.firstWhereOrNull(
        (l) => l.languageCode == langCode && l.countryCode == countryCode,
      );
      if (match != null) {
        currentLanguage.value = match;
      }
    }
  }

  Future<void> changeLanguage(
    LanguageModel language, {
    bool syncBackend = true,
  }) async {
    currentLanguage.value = language;
    await Get.updateLocale(language.locale);

    if (Get.isRegistered<StorageService>()) {
      await StorageService.to.saveLanguage(language.languageCode, language.countryCode);
      final cachedUser = StorageService.to.getUser();
      if (cachedUser != null) {
        await StorageService.to.saveUser(
          cachedUser.copyWith(language: language.languageCode),
        );
      }

      if (syncBackend &&
          StorageService.to.isLoggedIn() &&
          Get.isRegistered<AuthService>()) {
        try {
          final res = await AuthService.to.updateMe({
            'language': language.languageCode,
          });
          if (res.success) {
            final latest = res.data ?? StorageService.to.getUser();
            if (latest != null) {
              await StorageService.to.saveUser(
                latest.copyWith(language: language.languageCode),
              );
            }
          }
        } catch (_) {}
      }
    }
  }

  bool isCurrent(LanguageModel lang) {
    return currentLanguage.value.languageCode == lang.languageCode &&
        currentLanguage.value.countryCode == lang.countryCode;
  }
}
