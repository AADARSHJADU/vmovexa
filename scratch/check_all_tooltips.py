import os
import re

gov_dir = 'lib/app/modules/roles/government'

for root, _, files in os.walk(gov_dir):
    for f in files:
        if f.endswith('.dart'):
            path = os.path.join(root, f)
            with open(path, 'r', encoding='utf-8') as fp:
                for i, line in enumerate(fp, 1):
                    if 'tooltip' in line and '.tr' not in line:
                        m = re.search(r"tooltip\s*:\s*['\"]([^'\"]+)['\"]", line)
                        if m:
                            print(f"{f}:{i} -> tooltip: '{m.group(1)}'")
