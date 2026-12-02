with open('lib/app/modules/roles/government/create_campaign/views/gov_create_campaign_view.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i, l in enumerate(lines):
    if 'controller.objectives' in l:
        for j in range(max(0, i-10), min(len(lines), i+15)):
            print(f"{j+1}: {lines[j].strip()}")
