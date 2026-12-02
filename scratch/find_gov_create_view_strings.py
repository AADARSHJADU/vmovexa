import re

with open('lib/app/modules/roles/government/create_campaign/views/gov_create_campaign_view.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i, line in enumerate(lines[3300:], 3301):
    # find Text('...') or Text("...") without .tr
    matches = re.findall(r"Text\(\s*['\"]([^'\"]{4,})['\"]\s*[,)]", line)
    for m in matches:
        if '.tr' not in line:
            print(f"Line {i}: {m}")
