import 'package:vmovexa/app/data/models/user_model.dart';

class TechnicianProfile {
  final String name;
  final String role;
  final String techId;
  final String employeeId;
  final String? profilePicture;
  final String email;
  final String phoneNumber;
  final String companyName;
  final String branch;
  final String address;
  final String organizationName;
  final String language;
  final String timeZone;

  TechnicianProfile({
    required this.name,
    required this.role,
    required this.techId,
    required this.employeeId,
    this.profilePicture,
    required this.email,
    required this.phoneNumber,
    required this.companyName,
    required this.branch,
    required this.address,
    required this.organizationName,
    required this.language,
    required this.timeZone,
  });

  /// Maps backend UserModel fields identically to Web TechProfilePage & TechAccountSettingsPage.
  factory TechnicianProfile.fromUserModel(UserModel user) {
    final fullName = (user.name != null && user.name!.trim().isNotEmpty)
        ? user.name!.trim()
        : 'Hardware Technician';
    final displayRole = (user.role != null && user.role!.trim().isNotEmpty)
        ? user.role!.trim()
        : 'Field Engineer';
    final resolvedOrg = (user.organization?.name != null && user.organization!.name!.trim().isNotEmpty)
        ? user.organization!.name!.trim()
        : (user.organizationName != null && user.organizationName!.trim().isNotEmpty)
            ? user.organizationName!.trim()
            : 'Central Fleet Engineering Depot';
    final resolvedTechId = (user.enrollmentNo != null && user.enrollmentNo!.trim().isNotEmpty)
        ? user.enrollmentNo!.trim()
        : (user.code != null && user.code!.trim().isNotEmpty)
            ? user.code!.trim()
            : (user.id != null && user.id!.trim().isNotEmpty ? 'TECH-${user.id!.trim()}' : 'TECH-501');

    // TechAccountSettingsPage.jsx:
    // companyName: user.depot || user.organization?.name || 'Central Transit Maintenance Depot'
    final resolvedCompany = (user.depotName != null && user.depotName!.trim().isNotEmpty)
        ? user.depotName!.trim()
        : (user.companyName != null && user.companyName!.trim().isNotEmpty)
            ? user.companyName!.trim()
            : (user.organization?.name != null && user.organization!.name!.trim().isNotEmpty)
                ? user.organization!.name!.trim()
                : 'Central Transit Maintenance Depot';

    // TechAccountSettingsPage.jsx:
    // branch: user.branch || user.division || 'Electronics & IoT Engineering Wing'
    final resolvedBranch = (user.branch != null && user.branch!.trim().isNotEmpty)
        ? user.branch!.trim()
        : 'Electronics & IoT Engineering Wing';

    // TechAccountSettingsPage.jsx:
    // address: user.organization?.office_address || user.address || 'Bay 4, Central Depot Workshop, Mumbai, Maharashtra 400001'
    final resolvedAddress = (user.organization?.officeAddress != null &&
            user.organization!.officeAddress!.trim().isNotEmpty)
        ? user.organization!.officeAddress!.trim()
        : (user.officeAddress != null && user.officeAddress!.trim().isNotEmpty)
            ? user.officeAddress!.trim()
            : 'Bay 4, Central Depot Workshop, Mumbai, Maharashtra 400001';

    final resolvedLang = (user.language != null && user.language!.trim().isNotEmpty)
        ? user.language!.trim()
        : 'en';
    final resolvedTz = (user.timezone != null && user.timezone!.trim().isNotEmpty)
        ? user.timezone!.trim()
        : 'Asia/Kolkata';

    return TechnicianProfile(
      name: fullName,
      role: displayRole,
      techId: resolvedTechId,
      employeeId: resolvedTechId,
      profilePicture: user.avatarUrl,
      email: user.email ?? '',
      phoneNumber: user.phone ?? '',
      companyName: resolvedCompany,
      branch: resolvedBranch,
      address: resolvedAddress,
      organizationName: resolvedOrg,
      language: resolvedLang,
      timeZone: resolvedTz,
    );
  }

  TechnicianProfile copyWith({
    String? name,
    String? role,
    String? techId,
    String? employeeId,
    String? profilePicture,
    bool clearProfilePicture = false,
    String? email,
    String? phoneNumber,
    String? companyName,
    String? branch,
    String? address,
    String? organizationName,
    String? language,
    String? timeZone,
  }) {
    return TechnicianProfile(
      name: name ?? this.name,
      role: role ?? this.role,
      techId: techId ?? this.techId,
      employeeId: employeeId ?? this.employeeId,
      profilePicture: clearProfilePicture ? null : (profilePicture ?? this.profilePicture),
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      companyName: companyName ?? this.companyName,
      branch: branch ?? this.branch,
      address: address ?? this.address,
      organizationName: organizationName ?? this.organizationName,
      language: language ?? this.language,
      timeZone: timeZone ?? this.timeZone,
    );
  }

  factory TechnicianProfile.fromJson(Map<String, dynamic> json) {
    final resolvedTechId = json['techId'] ?? json['enrollment_no'] ?? json['code'] ?? '';
    return TechnicianProfile(
      name: json['name'] ?? '',
      role: json['role'] ?? '',
      techId: resolvedTechId,
      employeeId: json['employeeId'] ?? resolvedTechId,
      profilePicture: json['profilePicture'] ?? json['avatar_url'] ?? json['avatarUrl'],
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'] ?? json['phone'] ?? '',
      companyName: json['companyName'] ?? json['company_name'] ?? '',
      branch: json['branch'] ?? json['division'] ?? '',
      address: json['address'] ?? json['office_address'] ?? '',
      organizationName: json['organizationName'] ?? json['organization_name'] ?? '',
      language: json['language'] ?? 'en',
      timeZone: json['timeZone'] ?? json['timezone'] ?? 'Asia/Kolkata',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'role': role,
      'techId': techId,
      'employeeId': employeeId,
      'profilePicture': profilePicture,
      'email': email,
      'phoneNumber': phoneNumber,
      'companyName': companyName,
      'branch': branch,
      'address': address,
      'organizationName': organizationName,
      'language': language,
      'timeZone': timeZone,
    };
  }
}
