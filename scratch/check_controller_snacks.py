import os
import re

adv_dir = 'lib/app/modules/roles/advertiser'

def check_controller_snacks(fpath):
    with open(fpath, 'r', encoding='utf-8') as f:
        content = f.read()

    snacks = []
    # Find all Get.snackbar calls
    for m in re.finditer(r'Get\.snackbar\s*\((.*?)\);', content, re.DOTALL):
        snippet = m.group(1)
        start_pos = m.start()
        line_no = content[:start_pos].count('\n') + 1
        
        # Check if snippet has raw English strings
        # Look at the first 2 arguments (title, message)
        # Match e.g. 'Some string' or "Some string"
        # We want to see if any arg is NOT followed by .tr
        raw_args = []
        for arg in re.finditer(r'''(['"])(.*?)\1(?!\s*\.\s*tr)''', snippet):
            val = arg.group(2)
            if any(c.isalpha() for c in val) and not val.startswith('http') and not val in ['success', 'error', 'warning', 'info']:
                raw_args.append(val)
        if raw_args:
            snacks.append((line_no, raw_args, snippet.replace('\n', ' ')[:120]))
    return snacks

controllers = []
for root, dirs, files in os.walk(adv_dir):
    for f in files:
        if 'controller' in f and f.endswith('.dart'):
            controllers.append(os.path.join(root, f).replace('\\', '/'))

print(f"Checking {len(controllers)} controllers for raw Get.snackbar strings...")
for cpath in sorted(controllers):
    sn = check_controller_snacks(cpath)
    if sn:
        print(f"\n🚨 {cpath}:")
        for lno, args, snip in sn:
            print(f"  Line {lno}: {args}")
            print(f"       Code: {snip}")
