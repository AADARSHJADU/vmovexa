import glob, os, re

locales = ['en_us', 'hi_in', 'bn_in', 'te_in', 'mr_in', 'ta_in', 'gu_in', 'kn_in', 'ml_in', 'pa_in']
keys = ['common.refresh', 'refresh_profile_tooltip', 'gov_reports.of', 'active_days_of_7_count']

for loc in locales:
    p = f'lib/app/translations/locales/{loc}.dart'
    with open(p, 'r', encoding='utf-8') as f:
        content = f.read()
    missing = [k for k in keys if f"'{k}'" not in content and f'"{k}"' not in content]
    if missing:
        print(f"{loc} missing: {missing}")
    else:
        print(f"{loc}: all present")
