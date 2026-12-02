with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()
import re
for k in ['gov_campaign_details.of_7_days', 'gov_reports.of', 'gov_billing.of', 'active_days_of_7_count', 'common.refresh', 'refresh_profile_tooltip']:
    m = re.search(r"'" + re.escape(k) + r"'\s*:\s*'([^']*)'", text)
    if m:
        print(f"{k} => {m.group(1)}")
    else:
        print(f"{k} => NOT FOUND")
