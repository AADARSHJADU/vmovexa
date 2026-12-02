with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()

for k in ['slot_prime_transit', 'slot_full_day', 'slot_morning_rush', 'slot_evening_rush', 'badge_best', 'daily_transit_window_desc']:
    print(k, f"'{k}':" in text)
