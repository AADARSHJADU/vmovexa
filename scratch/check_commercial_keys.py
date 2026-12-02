with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()

for k in ['item_hardware_rental', 'item_creative_design', 'item_onboarding_setup', 'item_discount_volume', 'item_discount_promo', 'item_custom_fee']:
    print(k, f"'{k}':" in text)
