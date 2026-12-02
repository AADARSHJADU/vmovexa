import os
import re

gov_dir = 'lib/app/modules/roles/government'

for root, _, files in os.walk(gov_dir):
    for f in files:
        if f.endswith('.dart'):
            path = os.path.join(root, f)
            with open(path, 'r', encoding='utf-8') as fp:
                for i, line in enumerate(fp, 1):
                    if any(k in line for k in ['hintText:', 'labelText:', 'helperText:']) and '.tr' not in line:
                        m = re.search(r"(?:hintText|labelText|helperText)\s*:\s*['\"]([^'\"]+)['\"]", line)
                        if m:
                            val = m.group(1)
                            # Exclude technical examples like URLs, email domains, phone formats
                            if not (val.startswith('http') or '@' in val or re.match(r'^[0-9+\-()\s]+$', val)):
                                print(f"{f}:{i} -> {m.group(0)}")
