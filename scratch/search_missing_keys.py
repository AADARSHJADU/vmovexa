with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()

for k in ['logout', 'Logout', 'deleted', 'delete', 'expired', 'Expired', 'volume_discount', 'routes_not_found', 'onboarding']:
    matches = [line.strip() for line in text.split('\n') if k in line.lower()][:3]
    print(k, matches)
