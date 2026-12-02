# scratch/scan_lifecycle_widget.py
import re

with open('lib/app/modules/roles/advertiser/dashboard/views/campaign_lifecycle_flow_widget.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

print(f"Total lines in lifecycle widget: {len(lines)}")
for i, line in enumerate(lines, 1):
    s = line.strip()
    if s.startswith('//') or s.startswith('/*') or s.startswith('*'):
        continue
    # find string literals
    for m in re.finditer(r'Text\(\s*[\'"]([^\'"]+)[\'"]', s):
        val = m.group(1).strip()
        if not val.endswith('.tr') and len(val) > 1 and re.search(r'[a-zA-Z]{2,}', val):
            print(f"Line {i}: {val}")
