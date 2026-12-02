with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()

import re
for k in ['uploading_avatar_title', 'upload_failed_title', 'upload_error_title', 'verification_failed', 'submission_failed', 'campaigns', 'analytics']:
    m = re.search(r"'" + re.escape(k) + r"'\s*:\s*'([^']*)'", text)
    if m:
        print(f"{k} => {m.group(1)}")
    else:
        print(f"{k} => NOT FOUND")
