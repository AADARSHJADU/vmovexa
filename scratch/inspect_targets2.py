# inspect_targets2.py
def inspect(file_path, start_line, count):
    print(f"=== {file_path} (lines {start_line}-{start_line+count}) ===")
    with open(file_path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    for i in range(start_line-1, min(start_line-1+count, len(lines))):
        print(f"{i+1}: {lines[i]}", end='')
    print()

inspect('lib/app/modules/roles/advertiser/campaign_details/controllers/campaign_details_controller.dart', 760, 50)
inspect('lib/app/modules/roles/advertiser/campaign_details/controllers/campaign_details_controller.dart', 895, 35)
inspect('lib/app/modules/roles/advertiser/dashboard/controllers/advertiser_dashboard_controller.dart', 1180, 30)
inspect('lib/app/modules/roles/advertiser/dashboard/controllers/advertiser_dashboard_controller.dart', 1450, 45)
inspect('lib/app/modules/roles/advertiser/help_support/views/advertiser_support_history_view.dart', 260, 20)
inspect('lib/app/modules/roles/advertiser/help_support/views/advertiser_support_history_view.dart', 540, 25)
