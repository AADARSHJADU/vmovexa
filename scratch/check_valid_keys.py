with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()
for k in ["valid", "expiry", "exp", "till"]:
    matches = [line.strip() for line in text.split('\n') if f"'{k}" in line or f"_{k}" in line]
    print(k, matches[:5])
