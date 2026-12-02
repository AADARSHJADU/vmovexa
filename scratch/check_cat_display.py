with open('lib/app/modules/roles/government/create_campaign/views/gov_create_campaign_view.dart', 'r', encoding='utf-8') as f:
    text = f.read()

import re
for m in re.finditer(r'controller\.(campaignTypes|objectives|categories)', text):
    start = max(0, m.start() - 100)
    end = min(len(text), m.end() + 150)
    print("--- MATCH ---")
    print(text[start:end])
