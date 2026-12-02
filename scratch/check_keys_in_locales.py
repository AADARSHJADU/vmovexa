# scratch/check_keys_in_locales.py
import re

with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()

keys = set(re.findall(r"'([a-zA-Z0-9_\.]+)':", text))

candidates = [
    # 1. Lifecycle tab bar
    'visual_pipeline_tab', 'roles_actions_tab', 'status_matrix_tab',
    # 2. Campaign details tabs & action
    'tab_overview_client', 'tab_media_fleet', 'tab_schedule_budget', 'tab_payment_qr', 'start_broadcast',
    # 3. Notifications tabs
    'payments_tab', 'system_tab',
    # 4. Campaign types
    'type_brand_awareness', 'type_product_promotion', 'type_event', 'type_offer_promotion',
    # 5. Objectives
    'obj_increase_awareness', 'obj_drive_sales', 'obj_store_footfall', 'obj_product_launch', 'obj_lead_gen',
    # 6. Categories
    'cat_retail', 'cat_technology', 'cat_fashion', 'cat_automotive', 'cat_fmcg_grocery',
    'cat_real_estate', 'cat_entertainment', 'cat_healthcare', 'cat_education',
    # 7. Schedule presets & badges
    'launch_date_badge', 'expiry_date_badge', 'preset_daily', 'preset_weekdays', 'preset_weekends', 'preset_custom',
    'day_mon', 'day_tue', 'day_wed', 'day_thu', 'day_fri', 'day_sat', 'day_sun',
    'slot_prime_transit', 'slot_full_day', 'slot_morning_rush', 'slot_evening_rush', 'custom_time_slot',
    # 8. Labels
    'status_label', 'budget_label'
]

present = [c for c in candidates if c in keys]
missing = [c for c in candidates if c not in keys]

print(f"Total candidate keys: {len(candidates)}")
print(f"Already present ({len(present)}):", present)
print(f"Missing from locales ({len(missing)}):", missing)
