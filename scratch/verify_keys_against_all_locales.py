# verify_keys_against_all_locales.py
import re

locales = ['en_us', 'hi_in', 'bn_in', 'te_in', 'mr_in', 'ta_in', 'gu_in', 'kn_in', 'ml_in', 'pa_in']
all_keys_in_locales = {}

for loc in locales:
    with open(f'lib/app/translations/locales/{loc}.dart', 'r', encoding='utf-8') as f:
        txt = f.read()
    all_keys_in_locales[loc] = set(re.findall(r"'([a-zA-Z0-9_]+)':", txt))

keys_to_add = [
    'alert_title', 'analytics_tab', 'billing_invoices_guide_desc', 'billing_invoices_guide_title',
    'billing_tab', 'campaign_prefix', 'campaign_setup_guide_desc', 'campaign_setup_guide_title',
    'campaigns_tab', 'city', 'close_button', 'common_faqs', 'creative_specs_guide_desc',
    'creative_specs_guide_title', 'creatives_tab', 'daily_all_days', 'date_of_issue_prefix',
    'days_suffix', 'dialer_error_msg', 'dialer_error_title', 'email_error_msg', 'email_error_title',
    'error_title', 'faq_billing_gst_a', 'faq_billing_gst_q', 'faq_create_campaign_a',
    'faq_create_campaign_q', 'faq_creative_specs_a', 'faq_creative_specs_q', 'faq_smart_qr_a',
    'faq_smart_qr_q', 'four_hour_sla_desk_desc', 'operating_window', 'page_prefix',
    'passenger_scans_kpi', 'report_copied_success', 'reviews_count_suffix', 'scan_rate_kpi',
    'server_connection_error_msg', 'smart_qr_attribution', 'smart_qr_guide_desc',
    'smart_qr_guide_title', 'standard_operating_procedures_and_guides', 'success_title',
    'ticket_failed_msg', 'ticket_failed_title', 'tutorial_billing_invoices',
    'tutorial_campaign_setup', 'tutorial_creative_specs', 'tutorial_qr_telemetry',
    'payment_inst_cheque_label', 'payment_inst_cheque_desc', 'payment_inst_dd_label',
    'payment_inst_dd_desc', 'payment_inst_neft_label', 'payment_inst_neft_desc',
    'payment_inst_rtgs_label', 'payment_inst_rtgs_desc', 'payment_inst_imps_label',
    'payment_inst_imps_desc', 'payment_inst_upi_label', 'payment_inst_upi_desc',
    'payment_inst_bank_transfer_label', 'payment_inst_bank_transfer_desc',
    'payment_inst_cash_label', 'payment_inst_cash_desc', 'payment_inst_treasury_label',
    'payment_inst_treasury_desc', 'campaign_start_failed', 'campaign_pause_failed',
    'campaign_complete_failed', 'campaign_delete_failed', 'payment_link_send_failed',
    'payment_link_sent_title', 'payment_link_queued_msg', 'payment_link_channel_prompt',
    'campaign_started_success', 'campaign_completed_success', 'no_video_tutorials_available',
    'total_managed_lbl', 'amount_spent_lbl', 'delivered_lbl',
    'advertiser_password_updated_success', 'advertiser_password_update_failed',
    'channel_pref_update_failed', 'no_subject_fallback', 'general_category_fallback',
    'document_fallback', 'gallery_access_error', 'video_media_type', 'support_inquiry_fallback',
    'recent_fallback', 'detected_label', 'line_item_label', 'error_unexpected'
]

print(f"Total keys to add: {len(keys_to_add)}")
for loc in locales:
    overlap = all_keys_in_locales[loc].intersection(set(keys_to_add))
    print(f"{loc}: {len(overlap)} overlapping keys: {overlap if overlap else 'None'}")
