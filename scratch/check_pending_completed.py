with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()
print("'pending':", "'pending':" in text)
print("'completed':", "'completed':" in text)
print("'common.completed':", "'common.completed':" in text)
