with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()
print("'alert':", "'alert':" in text)
print("'update':", "'update':" in text)
print("'system':", "'system':" in text)
print("'cat_alert':", "'cat_alert':" in text)
print("'cat_update':", "'cat_update':" in text)
print("'cat_system':", "'cat_system':" in text)
