import re

locales = ['en_us', 'hi_in', 'bn_in', 'te_in', 'mr_in', 'ta_in', 'gu_in', 'kn_in', 'ml_in', 'pa_in']

locale_keys = {}
for loc in locales:
    p = f'lib/app/translations/locales/{loc}.dart'
    with open(p, 'r', encoding='utf-8') as f:
        keys = set(re.findall(r"'([a-zA-Z0-9_\.]+)':", f.read()))
        locale_keys[loc] = keys

# Check all keys in en_us that have gov_ or are used in gov module
gov_keys = set()
with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    for line in f:
        m = re.search(r"'([a-zA-Z0-9_\.]+)':", line)
        if m:
            k = m.group(1)
            if 'gov_' in k or 'government' in k:
                gov_keys.add(k)

print(f"Total gov keys in en_us: {len(gov_keys)}")

missing_in_other = {}
for loc in locales[1:]:
    diff = gov_keys - locale_keys[loc]
    missing_in_other[loc] = diff
    print(f"{loc}: {len(diff)} gov keys missing")

# Also check all .tr keys used in gov module
import os
tr_pattern = re.compile(r'''['"]([a-zA-Z0-9_\.]+)['"]\.tr''')
code_gov_keys = set()
for root, dirs, files in os.walk('lib/app/modules/roles/government'):
    for f in files:
        if f.endswith('.dart'):
            with open(os.path.join(root, f), 'r', encoding='utf-8') as df:
                code_gov_keys.update(tr_pattern.findall(df.read()))

print(f"\nTotal keys referenced via .tr in government code: {len(code_gov_keys)}")

missing_code_keys = {}
for loc in locales:
    diff = code_gov_keys - locale_keys[loc]
    missing_code_keys[loc] = diff
    print(f"{loc}: {len(diff)} keys from government code MISSING")

if any(missing_code_keys.values()):
    all_missing_code_keys = set().union(*missing_code_keys.values())
    print(f"\nUnion of all missing keys in code: {len(all_missing_code_keys)}")
    for k in sorted(all_missing_code_keys):
        print(f"  {k}")
