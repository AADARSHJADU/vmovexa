import re

files_to_check = [
    'lib/app/modules/roles/government/billing_invoices/views/gov_billing_invoices_view.dart',
    'lib/app/modules/roles/government/compliance_reports/views/gov_compliance_reports_view.dart',
    'lib/app/modules/roles/government/campaign_details/views/gov_campaign_details_view.dart',
    'lib/app/modules/roles/government/dashboard/views/government_dashboard_view.dart',
    'lib/app/modules/roles/government/help_support/views/gov_help_support_view.dart',
]

for file_path in files_to_check:
    print(f"\n=== Checking: {file_path} ===")
    with open(file_path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    for i, line in enumerate(lines, 1):
        clean = line.strip()
        if clean.startswith('//'):
            continue
        # Look for Text('...') where .tr is NOT called
        matches = re.findall(r"Text\(\s*['\"]([A-Za-z\s]{3,})['\"]\s*[,)]", clean)
        for m in matches:
            if '.tr' not in clean:
                print(f"  Line {i}: Text('{m}')")
        
        # Look for tooltip: '...'
        matches_tt = re.findall(r"tooltip\s*:\s*['\"]([A-Za-z\s]{3,})['\"]", clean)
        for m in matches_tt:
            if '.tr' not in clean:
                print(f"  Line {i}: tooltip: '{m}'")
        
        # Look for hintText: '...'
        matches_hint = re.findall(r"hintText\s*:\s*['\"]([A-Za-z\s]{3,})['\"]", clean)
        for m in matches_hint:
            if '.tr' not in clean:
                print(f"  Line {i}: hintText: '{m}'")
