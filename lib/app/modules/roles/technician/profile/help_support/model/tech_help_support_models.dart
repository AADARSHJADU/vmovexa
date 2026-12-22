import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ============================================================================
// 1. Contact / Engineering Escalation NOC Model
// ============================================================================
class TechContactInfo {
  final String theme; // 'slate', 'dark', 'blue', 'red'
  final String badge;
  final String title;
  final String description;
  final String ctaText;

  TechContactInfo({
    this.theme = 'slate',
    String? badge,
    String? title,
    String? description,
    String? ctaText,
  })  : badge = badge ?? 'tech_noc_badge'.tr,
        title = title ?? 'tech_noc_title'.tr,
        description = description ?? 'tech_noc_desc'.tr,
        ctaText = ctaText ?? 'tech_noc_cta'.tr;

  factory TechContactInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) return TechContactInfo();
    return TechContactInfo(
      theme: json['theme']?.toString() ?? 'slate',
      badge: json['badge']?.toString() ?? 'tech_noc_badge'.tr,
      title: json['title']?.toString() ?? 'tech_noc_title'.tr,
      description: json['description']?.toString() ?? 'tech_noc_desc'.tr,
      ctaText: json['ctaText']?.toString() ?? 'tech_noc_cta'.tr,
    );
  }
}

// ============================================================================
// 2. SOP Guides Model
// ============================================================================
class TechGuideItem {
  final String title;
  final String desc;
  final String icon; // 'Document', 'Car', 'Shield', 'Clock'
  final String? url;

  TechGuideItem({
    required this.title,
    required this.desc,
    required this.icon,
    this.url,
  });

  factory TechGuideItem.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return TechGuideItem(title: 'tech_guide_default_title'.tr, desc: '', icon: 'Document');
    }
    return TechGuideItem(
      title: json['title']?.toString() ?? 'tech_guide_default_title'.tr,
      desc: json['desc']?.toString() ?? '',
      icon: json['icon']?.toString() ?? 'Document',
      url: json['url']?.toString() ?? json['docUrl']?.toString() ?? json['pdfUrl']?.toString(),
    );
  }

  bool get hasPdf => true; // Always launchable as PDF

  IconData get iconData {
    switch (icon.toLowerCase()) {
      case 'car':
        return Icons.cable_outlined; // CAN-bus
      case 'shield':
        return Icons.security_update_good_outlined; // Firmware runbook
      case 'clock':
        return Icons.inventory_2_outlined; // Depot spares RMA
      case 'document':
      default:
        return Icons.tv_outlined; // Display mounting
    }
  }

  Color get iconColor {
    switch (icon.toLowerCase()) {
      case 'car':
        return const Color(0xFF3F7BF5); // Blue for CAN-bus
      case 'shield':
        return const Color(0xFF2ECC71); // Green for recovery
      case 'clock':
        return const Color(0xFFFFA726); // Orange for depot
      case 'document':
      default:
        return const Color(0xFFDA29F4); // Magenta/Pink for display
    }
  }
}

// ============================================================================
// 3. Technician FAQ Model
// ============================================================================
class TechFaqItem {
  final String question;
  final String answer;

  TechFaqItem({required this.question, required this.answer});

  factory TechFaqItem.fromJson(Map<String, dynamic>? json) {
    if (json == null) return TechFaqItem(question: '', answer: '');
    return TechFaqItem(
      question: json['q']?.toString() ?? json['question']?.toString() ?? json['title']?.toString() ?? '',
      answer: json['a']?.toString() ?? json['answer']?.toString() ?? json['content']?.toString() ?? '',
    );
  }
}

// ============================================================================
// 4. Video Academy Model
// ============================================================================
class TechVideoItem {
  final String id;
  final String title;
  final String duration;
  final String level;
  final String category;
  final String views;
  final String desc;
  final List<String> chapters;

  TechVideoItem({
    required this.id,
    required this.title,
    required this.duration,
    required this.level,
    required this.category,
    required this.views,
    required this.desc,
    this.chapters = const [],
  });

  factory TechVideoItem.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return TechVideoItem(
        id: '',
        title: '',
        duration: '',
        level: 'tech_level_intermediate'.tr,
        category: 'hardware'.tr,
        views: '',
        desc: '',
      );
    }

    List<String> ch = [];
    if (json['chapters'] is List) {
      ch = (json['chapters'] as List).map((e) => e.toString()).toList();
    }

    return TechVideoItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      level: json['level']?.toString() ?? 'tech_level_intermediate'.tr,
      category: json['category']?.toString() ?? 'hardware'.tr,
      views: json['views']?.toString() ?? '',
      desc: json['desc']?.toString() ?? '',
      chapters: ch,
    );
  }
}

class TechVideoAcademy {
  final String badge;
  final String title;
  final String description;
  final List<TechVideoItem> videos;

  TechVideoAcademy({
    String? badge,
    String? title,
    String? description,
    this.videos = const [],
  })  : badge = badge ?? 'tech_academy_badge'.tr,
        title = title ?? 'tech_academy_title'.tr,
        description = description ?? 'tech_academy_desc'.tr;

  factory TechVideoAcademy.fromJson(Map<String, dynamic>? json) {
    if (json == null) return TechVideoAcademy();
    List<TechVideoItem> vids = [];
    if (json['videos'] is List) {
      vids = (json['videos'] as List)
          .whereType<Map>()
          .map((v) => TechVideoItem.fromJson(Map<String, dynamic>.from(v)))
          .toList();
    }
    return TechVideoAcademy(
      badge: json['badge']?.toString() ?? 'tech_academy_badge'.tr,
      title: json['title']?.toString() ?? 'tech_academy_title'.tr,
      description: json['description']?.toString() ?? 'tech_academy_desc'.tr,
      videos: vids,
    );
  }
}

// ============================================================================
// 5. Aggregate Technician Help Content Model
// ============================================================================
class TechHelpContentModel {
  final String title;
  final String summary;
  final TechContactInfo contact;
  final List<TechGuideItem> guides;
  final List<TechFaqItem> faqs;
  final TechVideoAcademy? videoAcademy;

  TechHelpContentModel({
    required this.title,
    required this.summary,
    required this.contact,
    required this.guides,
    required this.faqs,
    this.videoAcademy,
  });

  factory TechHelpContentModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return TechHelpContentModel.defaultTechnicianHelp();

    Map<String, dynamic>? sections;
    if (json['sections'] is Map) {
      sections = Map<String, dynamic>.from(json['sections'] as Map);
    }

    final contact = TechContactInfo.fromJson(sections?['contact'] as Map<String, dynamic>?);

    List<TechGuideItem> guides = [];
    final rawGuides = sections?['guides'];
    if (rawGuides is List && rawGuides.isNotEmpty) {
      guides = rawGuides
          .whereType<Map>()
          .map((g) => TechGuideItem.fromJson(Map<String, dynamic>.from(g)))
          .toList();
    } else {
      guides = TechHelpContentModel.defaultGuides;
    }

    List<TechFaqItem> faqs = [];
    final rawFaqs = sections?['faqs'] ?? json['faqs'];
    if (rawFaqs is List && rawFaqs.isNotEmpty) {
      faqs = rawFaqs
          .whereType<Map>()
          .map((f) => TechFaqItem.fromJson(Map<String, dynamic>.from(f)))
          .toList();
    } else {
      faqs = TechHelpContentModel.defaultFaqs;
    }

    TechVideoAcademy? videoAcademy;
    if (sections?['videoAcademy'] is Map) {
      videoAcademy = TechVideoAcademy.fromJson(Map<String, dynamic>.from(sections!['videoAcademy'] as Map));
    } else {
      videoAcademy = TechHelpContentModel.defaultVideoAcademy;
    }

    return TechHelpContentModel(
      title: json['title']?.toString() ?? 'tech_help_main_title'.tr,
      summary: json['summary']?.toString() ?? 'tech_help_main_summary'.tr,
      contact: contact,
      guides: guides,
      faqs: faqs,
      videoAcademy: videoAcademy,
    );
  }

  factory TechHelpContentModel.defaultTechnicianHelp() {
    return TechHelpContentModel(
      title: 'tech_help_main_title'.tr,
      summary: 'tech_help_main_summary'.tr,
      contact: TechContactInfo(),
      guides: defaultGuides,
      faqs: defaultFaqs,
      videoAcademy: defaultVideoAcademy,
    );
  }

  static List<TechGuideItem> get defaultGuides => [
        TechGuideItem(
          title: 'tech_guide_1_title'.tr,
          desc: 'tech_guide_1_desc'.tr,
          icon: 'Document',
          url: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
        ),
        TechGuideItem(
          title: 'tech_guide_2_title'.tr,
          desc: 'tech_guide_2_desc'.tr,
          icon: 'Car',
          url: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
        ),
        TechGuideItem(
          title: 'tech_guide_3_title'.tr,
          desc: 'tech_guide_3_desc'.tr,
          icon: 'Shield',
          url: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
        ),
        TechGuideItem(
          title: 'tech_guide_4_title'.tr,
          desc: 'tech_guide_4_desc'.tr,
          icon: 'Clock',
          url: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
        ),
      ];

  static List<TechFaqItem> get defaultFaqs => [
        TechFaqItem(
          question: 'tech_faq_1_q'.tr,
          answer: 'tech_faq_1_a'.tr,
        ),
        TechFaqItem(
          question: 'tech_faq_2_q'.tr,
          answer: 'tech_faq_2_a'.tr,
        ),
        TechFaqItem(
          question: 'tech_faq_3_q'.tr,
          answer: 'tech_faq_3_a'.tr,
        ),
        TechFaqItem(
          question: 'tech_faq_4_q'.tr,
          answer: 'tech_faq_4_a'.tr,
        ),
      ];

  static TechVideoAcademy get defaultVideoAcademy => TechVideoAcademy(
        badge: 'tech_academy_badge'.tr,
        title: 'tech_academy_title'.tr,
        description: 'tech_academy_desc'.tr,
        videos: [
          TechVideoItem(
            id: 'tech-1',
            title: 'tech_vid_1_title'.tr,
            duration: 'tech_vid_1_dur'.tr,
            level: 'tech_level_advanced'.tr,
            category: 'tech_vid_1_cat'.tr,
            views: 'tech_vid_1_views'.tr,
            desc: 'tech_vid_1_desc'.tr,
            chapters: [
              'tech_vid_1_ch1'.tr,
              'tech_vid_1_ch2'.tr,
              'tech_vid_1_ch3'.tr,
              'tech_vid_1_ch4'.tr,
            ],
          ),
          TechVideoItem(
            id: 'tech-2',
            title: 'tech_vid_2_title'.tr,
            duration: 'tech_vid_2_dur'.tr,
            level: 'tech_level_intermediate'.tr,
            category: 'tech_vid_2_cat'.tr,
            views: 'tech_vid_2_views'.tr,
            desc: 'tech_vid_2_desc'.tr,
            chapters: [
              'tech_vid_2_ch1'.tr,
              'tech_vid_2_ch2'.tr,
              'tech_vid_2_ch3'.tr,
            ],
          ),
          TechVideoItem(
            id: 'tech-3',
            title: 'tech_vid_3_title'.tr,
            duration: 'tech_vid_3_dur'.tr,
            level: 'tech_level_beginner'.tr,
            category: 'tech_vid_3_cat'.tr,
            views: 'tech_vid_3_views'.tr,
            desc: 'tech_vid_3_desc'.tr,
            chapters: [
              'tech_vid_3_ch1'.tr,
              'tech_vid_3_ch2'.tr,
              'tech_vid_3_ch3'.tr,
            ],
          ),
          TechVideoItem(
            id: 'tech-4',
            title: 'tech_vid_4_title'.tr,
            duration: 'tech_vid_4_dur'.tr,
            level: 'tech_level_intermediate'.tr,
            category: 'tech_vid_4_cat'.tr,
            views: 'tech_vid_4_views'.tr,
            desc: 'tech_vid_4_desc'.tr,
            chapters: [
              'tech_vid_4_ch1'.tr,
              'tech_vid_4_ch2'.tr,
              'tech_vid_4_ch3'.tr,
            ],
          ),
        ],
      );
}

// ============================================================================
// 6. Support Ticket & Attachment Models
// ============================================================================
class SupportAttachmentModel {
  final String? url;
  final String? name;
  final String? fileType;
  final int? size;

  SupportAttachmentModel({
    this.url,
    this.name,
    this.fileType,
    this.size,
  });

  factory SupportAttachmentModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return SupportAttachmentModel();
    return SupportAttachmentModel(
      url: json['url']?.toString(),
      name: json['name']?.toString() ?? json['filename']?.toString(),
      fileType: json['fileType']?.toString() ?? json['type']?.toString(),
      size: json['size'] is int ? json['size'] as int : int.tryParse(json['size']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
        'url': url,
        'name': name,
        'fileType': fileType,
        if (size != null) 'size': size,
      };
}

class TechTicketMessageModel {
  final String id;
  final String sender; // 'user' or 'support' / 'admin'
  final String message;
  final String? createdAt;
  final List<SupportAttachmentModel> attachments;

  TechTicketMessageModel({
    required this.id,
    required this.sender,
    required this.message,
    this.createdAt,
    this.attachments = const [],
  });

  factory TechTicketMessageModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return TechTicketMessageModel(id: '', sender: 'user', message: '');
    }

    List<SupportAttachmentModel> atts = [];
    if (json['attachments'] is List) {
      atts = (json['attachments'] as List)
          .whereType<Map>()
          .map((a) => SupportAttachmentModel.fromJson(Map<String, dynamic>.from(a)))
          .toList();
    }

    final senderVal = json['sender']?.toString() ?? json['author']?.toString() ?? 'user';

    return TechTicketMessageModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      sender: senderVal,
      message: json['message']?.toString() ?? json['text']?.toString() ?? json['content']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? json['timestamp']?.toString(),
      attachments: atts,
    );
  }

  bool get isUser => sender.toLowerCase() == 'user' || sender.toLowerCase() == 'technician' || sender.toLowerCase() == 'me';
}

class TechSupportTicketModel {
  final String id;
  final String code;
  final String subject;
  final String category;
  final String priority; // 'low', 'medium', 'high', 'urgent'
  final String status; // 'open', 'in_progress', 'resolved', 'closed'
  final String description;
  final String? createdAt;
  final String? updatedAt;
  final List<SupportAttachmentModel> attachments;
  final List<TechTicketMessageModel> messages;

  TechSupportTicketModel({
    required this.id,
    required this.code,
    required this.subject,
    required this.category,
    this.priority = 'medium',
    this.status = 'open',
    required this.description,
    this.createdAt,
    this.updatedAt,
    this.attachments = const [],
    this.messages = const [],
  });

  bool get isOpen {
    final s = status.toLowerCase();
    return s == 'open' || s == 'in_progress' || s == 'in progress' || s == 'pending';
  }

  bool get isResolved => status.toLowerCase() == 'resolved';
  bool get isClosed => status.toLowerCase() == 'closed';

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'resolved':
        return const Color(0xFF2ECC71);
      case 'closed':
        return Colors.grey;
      case 'in_progress':
      case 'in progress':
        return const Color(0xFF3F7BF5);
      case 'open':
      default:
        return const Color(0xFFFFA726);
    }
  }

  Color get priorityColor {
    switch (priority.toLowerCase()) {
      case 'urgent':
      case 'critical':
        return const Color(0xFFFF4D4D);
      case 'high':
        return const Color(0xFFFF9800);
      case 'low':
        return const Color(0xFF2ECC71);
      case 'medium':
      default:
        return const Color(0xFF3F7BF5);
    }
  }

  factory TechSupportTicketModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return TechSupportTicketModel(id: '', code: '', subject: '', category: '', description: '');
    }

    List<SupportAttachmentModel> atts = [];
    if (json['attachments'] is List) {
      atts = (json['attachments'] as List)
          .whereType<Map>()
          .map((a) => SupportAttachmentModel.fromJson(Map<String, dynamic>.from(a)))
          .toList();
    }

    List<TechTicketMessageModel> msgs = [];
    if (json['messages'] is List) {
      msgs = (json['messages'] as List)
          .whereType<Map>()
          .map((m) => TechTicketMessageModel.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }

    return TechSupportTicketModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? json['ticketNumber']?.toString() ?? json['ticketId']?.toString() ?? 'TKT-0000',
      subject: json['subject']?.toString() ?? json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? 'General Hardware',
      priority: json['priority']?.toString() ?? 'medium',
      status: json['status']?.toString() ?? 'open',
      description: json['description']?.toString() ?? '',
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
      attachments: atts,
      messages: msgs,
    );
  }
}
