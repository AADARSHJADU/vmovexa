with open('scratch/insert_all_gov_keys.py', 'r', encoding='utf-8') as f:
    text = f.read()

for k in ['item_volume_discount', 'item_onboarding_fee', 'item_custom_surcharge', 'routes_not_found_msg', 'item_promo_concession', 'status_expired']:
    print(k, k in text)
