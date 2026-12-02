# scratch/audit_advertiser_full.py
import os
import re

locales = ['en_us', 'hi_in', 'bn_in', 'te_in', 'mr_in', 'ta_in', 'gu_in', 'kn_in', 'ml_in', 'pa_in']
locale_keys = {}

for loc in locales:
    fpath = f'lib/app/translations/locales/{loc}.dart'
    with open(fpath, 'r', encoding='utf-8') as f:
        content = f.read()
    keys = set(re.findall(r"'([a-zA-Z0-9_\.]+)':", content))
    locale_keys[loc] = keys
    print(f"Locale {loc}: {len(keys)} total keys")

# Scan all advertiser files
advertiser_dir = 'lib/app/modules/roles/advertiser'
all_tr_keys = set()
files_scanned = 0

for root, _, files in os.walk(advertiser_dir):
    for file in files:
        if file.endswith('.dart'):
            files_scanned += 1
            path = os.path.join(root, file)
            with open(path, 'r', encoding='utf-8') as f:
                txt = f.read()
            # Extract .tr keys: 'some_key'.tr or "some_key".tr
            found = re.findall(r"['\"]([a-zA-Z0-9_\.]+)['\"]\s*\.tr", txt)
            for k in found:
                all_tr_keys.add(k)

print(f"\nTotal Advertiser files scanned: {files_scanned}")
print(f"Total unique .tr keys referenced in Advertiser flow: {len(all_tr_keys)}")

missing_report = {}
for loc in locales:
    missing = all_tr_keys - locale_keys[loc]
    missing_report[loc] = missing
    print(f"Locale {loc}: missing {len(missing)} keys -> {missing if missing else 'None'}")

# Check key parity across all 10 locales for advertiser keys
inconsistent = set()
for k in all_tr_keys:
    locs_with_k = [loc for loc in locales if k in locale_keys[loc]]
    if len(locs_with_k) != 10:
        inconsistent.add(k)

print(f"\nKeys inconsistent across 10 locales: {len(inconsistent)} -> {inconsistent if inconsistent else 'None'}")
