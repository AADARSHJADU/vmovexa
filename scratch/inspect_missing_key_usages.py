import os, re

base_dir = "lib/app/modules/roles/advertiser"
from find_advertiser_missing_keys import missing_keys

for root, _, files in os.walk(base_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        filepath = os.path.join(root, f)
        with open(filepath, 'r', encoding='utf-8') as fp:
            lines = fp.readlines()
        for idx, line in enumerate(lines):
            for k in missing_keys:
                if f"'{k}'.tr" in line or f'"{k}".tr' in line or f"'{k}'.trParams" in line:
                    print(f"{f}:{idx+1} [{k}] -> {line.strip()[:90]}")
