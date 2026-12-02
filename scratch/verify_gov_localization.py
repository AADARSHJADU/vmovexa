import os
import re

gov_dir = 'lib/app/modules/roles/government'
locales = ['en_us', 'hi_in', 'bn_in', 'te_in', 'mr_in', 'ta_in', 'gu_in', 'kn_in', 'ml_in', 'pa_in']

# 1. Extract all .tr keys used in gov_dir
used_keys = set()
pattern = re.compile(r"['\"]([^'\"]+)['\"]\s*\.tr")

for root, _, files in os.walk(gov_dir):
    for f in files:
        if f.endswith('.dart'):
            path = os.path.join(root, f)
            with open(path, 'r', encoding='utf-8') as fp:
                content = fp.read()
                matches = pattern.findall(content)
                for m in matches:
                    used_keys.add(m)

print(f"Total unique .tr keys in government module: {len(used_keys)}")

# 2. Check each locale for missing keys
missing_per_locale = {}
for loc in locales:
    loc_file = f'lib/app/translations/locales/{loc}.dart'
    with open(loc_file, 'r', encoding='utf-8') as fp:
        loc_content = fp.read()
    
    missing = []
    for k in used_keys:
        # Check if key is defined: 'key': or "key":
        if f"'{k}':" not in loc_content and f'"{k}":' not in loc_content:
            missing.append(k)
    
    missing_per_locale[loc] = missing
    print(f"Locale {loc}: {len(missing)} missing keys")
    if missing:
        print(f"   Missing: {missing}")

# 3. Check for any remaining static Text('...') in views/widgets
print("\n--- Checking for suspicious hardcoded Text() widgets ---")
suspicious_count = 0
for root, _, files in os.walk(gov_dir):
    for f in files:
        if f.endswith('.dart'):
            path = os.path.join(root, f)
            with open(path, 'r', encoding='utf-8') as fp:
                for line_num, line in enumerate(fp, 1):
                    # Find Text('some text') without .tr
                    matches = re.findall(r"Text\(\s*['\"]([^'\"]{4,})['\"]\s*[,)]", line)
                    for m in matches:
                        # Exclude pure numbers, currency symbols, single chars, or formatting symbols
                        if not re.match(r"^[\d\s₹$€£%.,/\\:\-_+#@!?*()[\]{}|<>~`'=]+$", m) and '.tr' not in line:
                            print(f"{os.path.basename(path)}:{line_num} -> {m}")
                            suspicious_count += 1

print(f"Total suspicious hardcoded texts: {suspicious_count}")
