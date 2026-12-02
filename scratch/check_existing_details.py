locales = ['en_us', 'hi_in', 'bn_in', 'te_in', 'mr_in', 'ta_in', 'gu_in', 'kn_in', 'ml_in', 'pa_in']
for loc in locales:
    p = f'lib/app/translations/locales/{loc}.dart'
    with open(p, 'r', encoding='utf-8') as f:
        content = f.read()
    import re
    m1 = re.search(r"'enter_reason_hint'\s*:\s*'([^']*)'", content)
    m2 = re.search(r"'delete_failed'\s*:\s*'([^']*)'", content)
    print(f"{loc} -> enter_reason_hint: {m1.group(1) if m1 else 'NONE'}, delete_failed: {m2.group(1) if m2 else 'NONE'}")
