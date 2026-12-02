with open('lib/app/modules/roles/government/create_campaign/views/gov_create_campaign_view.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i, l in enumerate(lines):
    if '_buildDropdown' in l and ('(' in l):
        print(f"{i+1}: {l.strip()}")
