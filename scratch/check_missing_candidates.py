candidate_keys = [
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
    'mins_suffix',
    'm_ago',
    'h_ago',
    'd_ago',
    'scheduled',
    'ready_to_submit',
    'doc_status_uploaded',
    'doc_status_pending',
    'doc_status_approved',
    'doc_status_rejected',
    'video_cat_training',
    'video_cat_getting_started',
    'video_cat_navigation',
    'video_cat_emergency_sos',
    'video_cat_shift_end'
]

with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()

missing = []
present = []
for k in candidate_keys:
    if f"'{k}':" in text:
        present.append(k)
    else:
        missing.append(k)

print("PRESENT:", present)
print("MISSING:", missing)
