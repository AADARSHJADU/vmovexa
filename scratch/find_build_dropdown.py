with open('lib/app/modules/roles/government/create_campaign/views/gov_create_campaign_view.dart', 'r', encoding='utf-8') as f:
    text = f.read()

import re
m = re.search(r'Widget\s+_buildDropdown\s*\([^\)]*\)\s*\{', text)
if m:
    start = m.start()
    print(text[start:start+1200])
else:
    print("Not found")
