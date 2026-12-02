with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    content = f.read()

keys_to_test = [
    'gov_portal_subtitle',
    'gov_dashboard_campaigns',
    'gov_campaigns_header_sub',
    'gov_analytics_header_title',
    'gov_analytics_header_sub',
    'portal_settings',
    'portal_settings_sub',
    'uploading_avatar_title',
    'uploading_avatar_desc',
    'officer_avatar_updated_msg',
    'upload_failed_title',
    'unable_upload_photo_msg',
    'upload_error_title',
    'could_not_complete_upload',
    'could_not_save_invoice_file',
    'verification_failed',
    'submission_failed',
    'failed_start_broadcast',
    'failed_pause_broadcast',
    'gov_official_title',
    'default_transit_agency',
    'public_welfare_broadcast_preview',
    'online_video_stream',
    'transit_route',
    'transit_operator',
    'broadcast_fee_fallback'
]

for k in keys_to_test:
    if f"'{k}'" in content or f'"{k}"' in content:
        print(f"EXISTS: {k}")
    else:
        print(f"MISSING: {k}")
