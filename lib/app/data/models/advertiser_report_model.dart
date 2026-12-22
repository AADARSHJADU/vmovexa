import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';

class AdvertiserReportModel {
  final String id;
  final String title;
  final String format; // 'CSV' (or legacy 'HTML'/'PDF')
  final String generatedOn;
  final String status; // 'ready' | 'completed' | 'processing' | 'failed'
  final String? fileUrl;
  final Map<String, dynamic> summary;
  final Map<String, dynamic> params;

  AdvertiserReportModel({
    required this.id,
    required this.title,
    required this.format,
    required this.generatedOn,
    this.status = 'ready',
    this.fileUrl,
    this.summary = const {},
    this.params = const {},
  });

  factory AdvertiserReportModel.fromJson(Map<String, dynamic> json) {
    final formatVal = (json['file_format'] ?? json['format'] ?? 'csv').toString().toUpperCase();
    final dateVal = json['created_at'] ?? json['createdAt'] ?? json['generatedOn'];
    String formattedDate = '—';
    if (dateVal != null) {
      final parsed = DateTime.tryParse(dateVal.toString());
      if (parsed != null) {
        formattedDate = AdvertiserL10n.formatDateTime(parsed);
      } else {
        formattedDate = dateVal.toString();
      }
    }

    final parsedParams = json['params'] is Map
        ? Map<String, dynamic>.from(json['params'])
        : <String, dynamic>{};

    final rawType = json['report_type'] ?? json['reportType'] ?? json['type'];
    final title = json['title'] ??
        parsedParams['title'] ??
        (rawType?.toString().isNotEmpty == true ? rawType.toString() : '—');

    return AdvertiserReportModel(
      id: json['id']?.toString() ?? '—',
      title: title.toString(),
      format: formatVal,
      generatedOn: formattedDate,
      status: json['status']?.toString() ?? 'ready',
      fileUrl: (json['file_url'] ?? json['fileUrl'])?.toString(),
      summary: json['summary'] is Map ? Map<String, dynamic>.from(json['summary']) : {},
      params: parsedParams,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'file_format': format.toLowerCase(),
      'created_at': generatedOn,
      'status': status,
      if (fileUrl != null) 'file_url': fileUrl,
      'summary': summary,
      'params': params,
    };
  }
}

