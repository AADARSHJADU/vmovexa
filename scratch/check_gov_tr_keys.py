import os
import re

tr_pattern = re.compile(r'''['"]([a-zA-Z0-9_\.]+)['"]\.tr''')

# Check which existing .tr keys in government are present in en_us and other locales
with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    en_us_text = f.read()

en_keys = set(re.findall(r"'([a-zA-Z0-9_\.]+)':", en_us_text))

all_gov_tr_keys = set()
for root, dirs, files in os.walk('lib/app/modules/roles/government'):
    for f in files:
        if f.endswith('.dart'):
            with open(os.path.join(root, f), 'r', encoding='utf-8') as file:
                t = file.read()
                all_gov_tr_keys.update(tr_pattern.findall(t))

missing_in_en = [k for k in sorted(all_gov_tr_keys) if k not in en_keys]
print(f"Total .tr keys used in Government: {len(all_gov_tr_keys)}")
print(f"Keys used in Government that are MISSING in en_us: {len(missing_in_en)}")
for k in missing_in_en:
    print(f"  MISSING: {k}")
