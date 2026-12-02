# scratch/inspect_deep_tabs_dropdowns.py

def inspect_lines(path, start, end):
    print(f"\n==================== {path} ({start}-{end}) ====================")
    with open(path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    for i in range(max(0, start - 1), min(len(lines), end)):
        print(f"{i+1}: {lines[i]}", end='')

# 1. Lifecycle flow tabs
inspect_lines('lib/app/modules/roles/advertiser/dashboard/views/campaign_lifecycle_flow_widget.dart', 110, 150)

# 2. Schedule presets in create campaign
inspect_lines('lib/app/modules/roles/advertiser/create_campaign/views/create_campaign_view.dart', 1320, 1345)

# 3. Objectives & categories in create campaign controller
inspect_lines('lib/app/modules/roles/advertiser/create_campaign/controllers/create_campaign_controller.dart', 60, 105)

# 4. Dashboard sorting in dashboard controller
inspect_lines('lib/app/modules/roles/advertiser/dashboard/controllers/advertiser_dashboard_controller.dart', 790, 820)
inspect_lines('lib/app/modules/roles/advertiser/dashboard/views/advertiser_dashboard_view.dart', 700, 750)

# 5. Raise ticket dropdowns
inspect_lines('lib/app/modules/roles/advertiser/help_support/views/advertiser_raise_ticket_view.dart', 130, 205)

# 6. Analytics tabs
inspect_lines('lib/app/modules/roles/advertiser/campaign_analytics/views/campaign_analytics_view.dart', 685, 720)
inspect_lines('lib/app/modules/roles/advertiser/campaign_analytics/controllers/campaign_analytics_controller.dart', 35, 60)

# 7. Campaign details tabs
inspect_lines('lib/app/modules/roles/advertiser/campaign_details/views/campaign_details_view.dart', 1715, 1750)
inspect_lines('lib/app/modules/roles/advertiser/campaign_details/controllers/campaign_details_controller.dart', 50, 75)

# 8. Notifications tabs
inspect_lines('lib/app/modules/roles/advertiser/notifications/views/advertiser_notifications_view.dart', 185, 215)
inspect_lines('lib/app/modules/roles/advertiser/notifications/controllers/advertiser_notifications_controller.dart', 20, 45)

# 9. Support history tabs
inspect_lines('lib/app/modules/roles/advertiser/help_support/views/advertiser_support_history_view.dart', 210, 240)
inspect_lines('lib/app/modules/roles/advertiser/help_support/controllers/advertiser_support_history_controller.dart', 20, 45)

# 10. Billing tabs
inspect_lines('lib/app/modules/roles/advertiser/billing/views/advertiser_billing_view.dart', 430, 465)
