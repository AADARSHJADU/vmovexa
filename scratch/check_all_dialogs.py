import os
import re

adv_dir = 'lib/app/modules/roles/advertiser'

def check_dialogs(fpath):
    with open(fpath, 'r', encoding='utf-8') as f:
        content = f.read()

    dialog_matches = []
    # Match Get.dialog, Get.bottomSheet, showDialog, showModalBottomSheet
    for m in re.finditer(r'(Get\.dialog|Get\.bottomSheet|showDialog|showModalBottomSheet)\s*\(', content):
        start = m.start()
        line_no = content[:start].count('\n') + 1
        # Extract next 600 characters
        snippet = content[start:start+1200]
        # Check if there are any Text('...') without .tr in this snippet
        for tm in re.finditer(r'''Text\(\s*(?:const\s+)?(['"])(.*?)\1(?!\s*\.\s*tr)''', snippet):
            val = tm.group(2).strip()
            if any(c.isalpha() for c in val) and not val.startswith('$') and not val in ['monospace', 'NA']:
                dialog_matches.append((line_no, m.group(1), val, snippet[:150].replace('\n', ' ')))

    return dialog_matches

for root, dirs, files in os.walk(adv_dir):
    for f in files:
        if f.endswith('.dart'):
            fpath = os.path.join(root, f).replace('\\', '/')
            res = check_dialogs(fpath)
            if res:
                print(f"\n💬 {fpath}:")
                for lno, kind, val, snip in res:
                    print(f"  Line {lno}: [{kind}] Text(\"{val}\") without .tr")
                    print(f"       Code: {snip}")
