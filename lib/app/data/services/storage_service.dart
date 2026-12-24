import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/driver_models.dart';

class StorageService extends GetxService {
  static StorageService get to => Get.find<StorageService>();

  late SharedPreferences _prefs;

  static const String _keyAccessToken = 'vmovexa_access_token';
  static const String _keyRefreshToken = 'vmovexa_refresh_token';
  static const String _keyUser = 'vmovexa_user';
  static const String _keyRole = 'vmovexa_current_role';
  static const String _keyLanguageCode = 'vmovexa_language_code';
  static const String _keyCountryCode = 'vmovexa_country_code';
  static const String _keyThemeMode = 'vmovexa_theme_mode';

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // Save access & refresh tokens
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await _prefs.setString(_keyAccessToken, accessToken);
    await _prefs.setString(_keyRefreshToken, refreshToken);
  }

  // Save entire auth session
  Future<void> saveAuthData({
    required String accessToken,
    required String refreshToken,
    UserModel? user,
  }) async {
    await saveTokens(accessToken: accessToken, refreshToken: refreshToken);
    if (user != null) {
      await saveUser(user);
    }
  }

  // Save user profile
  Future<void> saveUser(UserModel user) async {
    await _prefs.setString(_keyUser, jsonEncode(user.toJson()));
    if (user.role != null) {
      await _prefs.setString(_keyRole, user.displayRole);
    }
  }

  // Retrieve access token
  String? getAccessToken() {
    return _prefs.getString(_keyAccessToken);
  }

  // Retrieve refresh token
  String? getRefreshToken() {
    return _prefs.getString(_keyRefreshToken);
  }

  // Retrieve user model
  UserModel? getUser() {
    final userJson = _prefs.getString(_keyUser);
    if (userJson != null) {
      try {
        return UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
      } catch (_) {}
    }
    return null;
  }

  // Retrieve current active role
  String? getCurrentRole() {
    return _prefs.getString(_keyRole);
  }

  Future<void> setCurrentRole(String role) async {
    await _prefs.setString(_keyRole, role);
  }

  // Check if session exists
  bool isLoggedIn() {
    final token = getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // Language persistence
  Future<void> saveLanguage(String languageCode, String countryCode) async {
    await _prefs.setString(_keyLanguageCode, languageCode);
    await _prefs.setString(_keyCountryCode, countryCode);
  }

  String getLanguageCode() {
    return _prefs.getString(_keyLanguageCode) ?? 'en';
  }

  String getCountryCode() {
    return _prefs.getString(_keyCountryCode) ?? 'US';
  }

  // Theme mode persistence ('light', 'dark', 'system')
  Future<void> saveThemeMode(String mode) async {
    await _prefs.setString(_keyThemeMode, mode);
  }

  String getThemeMode() {
    return _prefs.getString(_keyThemeMode) ?? 'dark';
  }

  static const String _keyCampaignDraft = 'vmovexa_draft_campaign';

  // Save campaign draft
  Future<void> saveCampaignDraft(Map<String, dynamic> data) async {
    await _prefs.setString(_keyCampaignDraft, jsonEncode(data));
  }

  // Get campaign draft
  Map<String, dynamic>? getCampaignDraft() {
    final raw = _prefs.getString(_keyCampaignDraft);
    if (raw != null && raw.isNotEmpty) {
      try {
        return jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {}
    }
    return null;
  }

  // Has campaign draft
  bool hasCampaignDraft() {
    final raw = _prefs.getString(_keyCampaignDraft);
    return raw != null && raw.isNotEmpty;
  }

  // Clear campaign draft
  Future<void> clearCampaignDraft() async {
    await _prefs.remove(_keyCampaignDraft);
  }

  static const String _keyGovCampaignDraft = 'vmovexa_draft_gov_campaign';

  // Save government campaign draft
  Future<void> saveGovCampaignDraft(Map<String, dynamic> data) async {
    await _prefs.setString(_keyGovCampaignDraft, jsonEncode(data));
  }

  // Get government campaign draft
  Map<String, dynamic>? getGovCampaignDraft() {
    final raw = _prefs.getString(_keyGovCampaignDraft);
    if (raw != null && raw.isNotEmpty) {
      try {
        return jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {}
    }
    return null;
  }

  // Has government campaign draft
  bool hasGovCampaignDraft() {
    final raw = _prefs.getString(_keyGovCampaignDraft);
    return raw != null && raw.isNotEmpty;
  }

  // Clear government campaign draft
  Future<void> clearGovCampaignDraft() async {
    await _prefs.remove(_keyGovCampaignDraft);
  }

  static const String _keyLocalIncidents = 'vmovexa_local_driver_incidents';

  /// Save or update a locally reported driver incident
  Future<void> saveLocalIncident(DriverIncidentItem incident) async {
    try {
      final list = getLocalIncidents();
      list.removeWhere((item) =>
        (item.id != null && incident.id != null && item.id == incident.id) ||
        (item.ticketNumber != null && incident.ticketNumber != null && item.ticketNumber == incident.ticketNumber)
      );
      list.insert(0, incident);
      if (list.length > 50) list.removeRange(50, list.length);
      final jsonList = list.map((e) => e.toJson()).toList();
      await _prefs.setString(_keyLocalIncidents, jsonEncode(jsonList));
    } catch (_) {}
  }

  /// Retrieve locally saved driver incidents
  List<DriverIncidentItem> getLocalIncidents() {
    try {
      final raw = _prefs.getString(_keyLocalIncidents);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded
              .whereType<Map>()
              .map((e) => DriverIncidentItem.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
    } catch (_) {}
    return [];
  }

  // Clear session on logout
  Future<void> clearAuth() async {
    await _prefs.remove(_keyAccessToken);
    await _prefs.remove(_keyRefreshToken);
    await _prefs.remove(_keyUser);
    await _prefs.remove(_keyRole);
  }
}
