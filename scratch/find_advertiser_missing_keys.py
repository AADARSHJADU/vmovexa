import os, re

base_dir = "lib/app/modules/roles/advertiser"
locales_dir = "lib/app/translations/locales"

tr_pattern = re.compile(r'[\'\"]([a-zA-Z0-9_\.\-]+)[\'\"]\.tr')
tr_params_pattern = re.compile(r'[\'\"]([a-zA-Z0-9_\.\-]+)[\'\"]\.trParams')

used_tr_keys = set()
for root, _, files in os.walk(base_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        filepath = os.path.join(root, f)
        with open(filepath, 'r', encoding='utf-8') as fp:
            content = fp.read()
        for k in tr_pattern.findall(content):
            used_tr_keys.add(k)
        for k in tr_params_pattern.findall(content):
            used_tr_keys.add(k)

loc_file = os.path.join(locales_dir, "en_us.dart")
with open(loc_file, 'r', encoding='utf-8') as fp:
    loc_content = fp.read()

missing_keys = []
for k in sorted(used_tr_keys):
    if f"'{k}'" not in loc_content and f'"{k}"' not in loc_content:
        missing_keys.append(k)

print(f"Total missing keys: {len(missing_keys)}")
for k in missing_keys:
    print(k)
