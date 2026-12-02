# scratch/scan_data_structures.py
import re

with open('lib/app/modules/roles/advertiser/dashboard/views/campaign_lifecycle_flow_widget.dart', 'r', encoding='utf-8') as f:
    text = f.read()

for m in re.finditer(r"(?:title|name|label|desc|description|header):\s*['\"]([^'\"]+)['\"]", text):
    v = m.group(1).strip()
    if not v.endswith('.tr') and len(v) > 2 and re.search(r'[a-zA-Z]{2,}', v):
        print(f"Lifecycle widget: {m.group(0)}")
