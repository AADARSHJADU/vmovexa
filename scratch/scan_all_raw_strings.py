# scratch/scan_all_raw_strings.py
import re

def check_file(path):
    print(f"\n=== Checking {path} ===")
    with open(path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    for idx, line in enumerate(lines, 1):
        s = line.strip()
        if s.startswith('//') or s.startswith('/*') or s.startswith('*'):
            continue
        # Look for Text('...') or Text("...") without .tr
        matches = re.finditer(r'Text\(\s*[\'"]([^\'"]+)[\'"]', s)
        for m in matches:
            val = m.group(1).strip()
            if not val.endswith('.tr') and len(val) > 1 and re.search(r'[a-zA-Z]{2,}', val):
                # Filter out pure format codes
                if not re.match(r'^(?:HH:mm|yyyy-MM-dd|INR|USD|₹|\$|TICKET)$', val):
                    print(f"Line {idx}: {val}  | {s[:80]}")

check_file('lib/app/modules/roles/advertiser/dashboard/views/campaign_lifecycle_flow_widget.dart')
check_file('lib/app/modules/roles/advertiser/create_campaign/views/create_campaign_view.dart')
check_file('lib/app/modules/roles/advertiser/campaign_details/views/campaign_details_view.dart')
check_file('lib/app/modules/roles/advertiser/notifications/views/advertiser_notifications_view.dart')
check_file('lib/app/modules/roles/advertiser/widgets/advertiser_drawer_widget.dart')
