with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()
print("'yes':", "'yes':" in text)
print("'no':", "'no':" in text)
print("'fatalities':", "'fatalities':" in text)
print("'injured_count':", "'injured_count':" in text)
print("'ambulance_label':", "'ambulance_label':" in text)
print("'police_label':", "'police_label':" in text)
print("'towing_label':", "'towing_label':" in text)
