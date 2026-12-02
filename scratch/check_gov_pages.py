with open('lib/app/routes/app_pages.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

in_gov = False
for i, l in enumerate(lines):
    if 'gov' in l.lower() or 'government' in l.lower():
        print(f"{i+1}: {l.strip()}")
