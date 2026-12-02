# scratch/view_already_present.py
import re

with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()

already_present = [
    'start_broadcast', 'system_tab', 'type_brand_awareness', 'type_product_promotion',
    'type_event', 'type_offer_promotion', 'cat_retail', 'cat_technology', 'cat_fashion',
    'cat_automotive', 'cat_fmcg_grocery', 'cat_real_estate', 'cat_entertainment',
    'cat_healthcare', 'cat_education', 'launch_date_badge', 'expiry_date_badge',
    'slot_prime_transit', 'slot_full_day', 'slot_morning_rush', 'slot_evening_rush',
    'status_label'
]

for k in already_present:
    m = re.search(r"'" + k + r"':\s*'([^']+)'", text)
    if m:
        print(f"{k}: {m.group(1)}")
