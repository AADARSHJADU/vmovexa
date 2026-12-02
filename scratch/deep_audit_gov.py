import os
import re

gov_dir = 'lib/app/modules/roles/government'
locales = ['en_us', 'hi_in', 'bn_in', 'te_in', 'mr_in', 'ta_in', 'gu_in', 'kn_in', 'ml_in', 'pa_in']

print("=== 1. SCANNING ALL FILES IN GOVERNMENT MODULE ===")
dart_files = []
for root, _, files in os.walk(gov_dir):
    for f in files:
        if f.endswith('.dart'):
            dart_files.append(os.path.join(root, f).replace('\\', '/'))

print(f"Total files: {len(dart_files)}\n")

# Pattern for string literals in UI
# We want to identify strings that look like English text shown to users:
# - At least 2 letters
# - Not pure symbols, dates, numbers, hex colors, route paths (/routes), asset paths (assets/...), URLs (http...)
# - Not SVG strings, keys, or technical identifiers (snake_case or camelCase single tokens without spaces)

def is_user_facing_english(s):
    s = s.strip()
    if len(s) < 2:
        return False
    # Exclude technical strings
    if s.startswith('/') or s.startswith('assets/') or s.startswith('http://') or s.startswith('https://'):
        return False
    if s.startswith('#') or s.startswith('0x'):
        return False
    if re.match(r'^[a-z0-9_.]+$', s): # snake_case key or technical id
        return False
    if re.match(r'^[A-Z0-9_]+$', s): # CONSTANT_CASE
        return False
    if re.match(r'^[\d\s₹$€£%.,/\\:\-_+#@!?*()[\]{}|<>~`\'"=&]+$', s):
        return False
    if re.match(r'^[0-9]+(?:\.[0-9]+)?(?:[a-zA-Z%]+)?$', s):
        return False
    # If contains spaces and letters, or uppercase and lowercase letters like 'Some Text'
    if re.search(r'[a-zA-Z]{2,}', s):
        return True
    return False

# 1. Check for .tr usage and ensure key exists in all 10 locales
print("=== 2. CHECKING MISSING .tr KEYS IN LOCALES ===")
tr_key_pattern = re.compile(r"['\"]([^'\"]+)['\"]\s*\.tr")
used_tr_keys = {}
for path in dart_files:
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
    for line_num, line in enumerate(content.split('\n'), 1):
        for m in tr_key_pattern.findall(line):
            if m not in used_tr_keys:
                used_tr_keys[m] = []
            used_tr_keys[m].append(f"{os.path.basename(path)}:{line_num}")

print(f"Total unique .tr keys used in Government: {len(used_tr_keys)}")

locale_missing = {loc: [] for loc in locales}
for loc in locales:
    with open(f'lib/app/translations/locales/{loc}.dart', 'r', encoding='utf-8') as f:
        loc_content = f.read()
    for k in used_tr_keys:
        if f"'{k}':" not in loc_content and f'"{k}":' not in loc_content:
            locale_missing[loc].append(k)

for loc, missing in locale_missing.items():
    print(f"Locale {loc}: {len(missing)} missing keys")
    if missing:
        print(f"   Missing: {missing[:10]}")

# 3. Check for raw Text('...') or Text("...") without .tr
print("\n=== 3. CHECKING HARDCODED STRINGS IN Text(...) ===")
text_pattern = re.compile(r"Text\(\s*['\"]([^'\"]+)['\"]")
for path in dart_files:
    with open(path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    for i, line in enumerate(lines, 1):
        if line.strip().startswith('//'):
            continue
        for m in text_pattern.findall(line):
            if '.tr' not in line and is_user_facing_english(m):
                print(f"{os.path.basename(path)}:{i} -> Text('{m}')")

# 4. Check for hints, labels in InputDecoration
print("\n=== 4. CHECKING HARDCODED InputDecoration (hintText, labelText) ===")
input_pattern = re.compile(r"(?:hintText|labelText|helperText)\s*:\s*['\"]([^'\"]+)['\"]")
for path in dart_files:
    with open(path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    for i, line in enumerate(lines, 1):
        if line.strip().startswith('//'):
            continue
        for m in input_pattern.findall(line):
            if '.tr' not in line and is_user_facing_english(m):
                print(f"{os.path.basename(path)}:{i} -> InputDecoration: '{m}'")

# 5. Check for Snackbars, Dialogs
print("\n=== 5. CHECKING HARDCODED Get.snackbar / Get.dialog ===")
snackbar_pattern = re.compile(r"Get\.(?:snackbar|defaultDialog|dialog)\s*\(\s*['\"]([^'\"]+)['\"]")
for path in dart_files:
    with open(path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    for i, line in enumerate(lines, 1):
        if line.strip().startswith('//'):
            continue
        for m in snackbar_pattern.findall(line):
            if '.tr' not in line and is_user_facing_english(m):
                print(f"{os.path.basename(path)}:{i} -> Snackbar/Dialog: '{m}'")

# 6. Check for Tab labels or Dropdown items
print("\n=== 6. CHECKING HARDCODED Dropdown / Tab labels ===")
tab_pattern = re.compile(r"['\"]label['\"]\s*:\s*['\"]([^'\"]+)['\"]")
for path in dart_files:
    with open(path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    for i, line in enumerate(lines, 1):
        if line.strip().startswith('//'):
            continue
        for m in tab_pattern.findall(line):
            if '.tr' not in line and is_user_facing_english(m):
                print(f"{os.path.basename(path)}:{i} -> 'label': '{m}'")

