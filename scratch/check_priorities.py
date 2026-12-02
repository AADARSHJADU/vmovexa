with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()

for k in ['urgent', 'critical', 'high', 'medium', 'low', 'tab_open', 'tab_resolved', 'tab_closed']:
    print(k, f"'{k}':" in text)
