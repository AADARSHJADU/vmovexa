import re

with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()

terms = [
    'Campaign Name', 'Brand / Product', 'Campaign Type', 'Objective', 'Category',
    'Nodal Officer', 'Department', 'Contact Phone', 'Official Email', 'City & Region',
    'Department Address', 'Broadcast Start', 'Broadcast End', 'Timezone',
    'Payment Invoice Summary', 'Dynamic QR Code Identity', 'SCAN WITH CAMERA',
    'Selected Routes', 'Transit Buses', 'Total Screens', 'Priority Dispatch'
]

for t in terms:
    pattern = rf"['\"]([^'\"]+)['\"]\s*:\s*['\"]([^'\"]*{re.escape(t)}[^'\"]*)['\"]"
    matches = re.findall(pattern, text, re.IGNORECASE)
    if matches:
        print(f"MATCH FOR '{t}':", matches[:3])
    else:
        print(f"NO MATCH: '{t}'")
