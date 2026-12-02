with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()

import re
for k in ['campaign_name_hint', 'campaign_desc_hint', 'start_time_label', 'end_time_label', 'status_active', 'pending', 'in_progress', 'completed']:
    m = re.search(r"'" + re.escape(k) + r"'\s*:\s*'([^']*)'", text)
    if m:
        print(f"{k} => {m.group(1)}")
    else:
        print(f"{k} => NOT FOUND")
