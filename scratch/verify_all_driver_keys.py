import os
import re

locales = ['en_us', 'hi_in', 'bn_in', 'te_in', 'mr_in', 'ta_in', 'gu_in', 'kn_in', 'ml_in', 'pa_in']

locale_keys = {}

key_pattern = re.compile(r"'([a-zA-Z0-9_\.]+)':")

for loc in locales:
    p = f'lib/app/translations/locales/{loc}.dart'
    with open(p, 'r', encoding='utf-8') as f:
        text = f.read()
    keys = set(key_pattern.findall(text))
    locale_keys[loc] = keys
    print(f"Loaded {len(keys)} keys from {loc}.dart")

# Keys newly added
new_keys = [
    'wo_cat_tyres_wheels',
    'wo_cat_body_exterior',
    'wo_cat_ac_hvac',
    'wo_cat_gps_device',
    'wo_cat_display_media',
    'wo_cat_fuel_system',
    'wo_cat_lights_signals',
    'wo_cat_doors_windows',
    'wo_cat_seats_interior',
    'wo_cat_other',
    'no_hospital_specified',
    'location_not_specified',
    'commercial_driver',
    'doc_valid',
    'exp_prefix',
    'valid_till_prefix',
    'doc_status_uploaded',
    'doc_status_pending',
    'doc_status_approved',
    'doc_status_rejected',
    'mins_suffix',
    'm_ago',
    'h_ago',
    'd_ago',
    'yesterday',
    'video_cat_training',
    'video_cat_getting_started',
    'video_cat_navigation',
    'video_cat_emergency_sos',
    'video_cat_shift_end'
]

print("\n--- CHECKING NEW KEYS ACROSS ALL 10 LOCALES ---")
all_ok = True
for k in new_keys:
    missing_in = [loc for loc in locales if k not in locale_keys[loc]]
    if missing_in:
        print(f"MISSING '{k}' in: {missing_in}")
        all_ok = False

if all_ok:
    print("ALL 30 new keys present across all 10 locales!")

# Scan all .dart files in driver module for .tr usage
print("\n--- SCANNING DRIVER MODULE FOR TRANSLATION KEYS ---")
tr_pattern = re.compile(r"'([a-zA-Z0-9_\.]+)'\.tr")
driver_keys = set()
for root, dirs, files in os.walk('lib/app/modules/roles/driver'):
    for f in files:
        if f.endswith('.dart'):
            with open(os.path.join(root, f), 'r', encoding='utf-8') as df:
                content = df.read()
                matches = tr_pattern.findall(content)
                driver_keys.update(matches)

print(f"Found {len(driver_keys)} unique keys used in driver module with .tr")

missing_any = {}
for k in sorted(driver_keys):
    missing_locs = [loc for loc in locales if k not in locale_keys[loc]]
    if missing_locs:
        missing_any[k] = missing_locs

if not missing_any:
    print("SUCCESS! Zero missing keys in driver module across all 10 locales!")
else:
    print(f"WARNING: {len(missing_any)} keys missing in some locales:")
    for k, locs in missing_any.items():
        print(f"  {k} missing in: {locs}")
