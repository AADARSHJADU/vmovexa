# inspect_targets.py
def inspect(file_path, start_line, count):
    print(f"=== {file_path} (lines {start_line}-{start_line+count}) ===")
    with open(file_path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    for i in range(start_line-1, min(start_line-1+count, len(lines))):
        print(f"{i+1}: {lines[i]}", end='')
    print()

inspect('lib/app/modules/roles/advertiser/record_offline_payment/controllers/record_offline_payment_controller.dart', 35, 75)
inspect('lib/app/modules/roles/advertiser/change_password/controllers/advertiser_change_password_controller.dart', 115, 30)
inspect('lib/app/modules/roles/advertiser/notification_settings/controllers/advertiser_notification_settings_controller.dart', 75, 20)
inspect('lib/app/modules/roles/advertiser/reports/views/advertiser_reports_view.dart', 625, 30)
inspect('lib/app/modules/roles/advertiser/help_support/views/advertiser_help_support_view.dart', 1000, 15)
