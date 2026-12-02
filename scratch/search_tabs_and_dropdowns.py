# scratch/search_tabs_and_dropdowns.py
import os
import re

adv_dir = 'lib/app/modules/roles/advertiser'

for root, _, files in os.walk(adv_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        p = os.path.join(root, f)
        rel = os.path.relpath(p, adv_dir)
        with open(p, 'r', encoding='utf-8') as file:
            text = file.read()
            lines = text.splitlines()

        for i, l in enumerate(lines):
            # Check for tabs or custom tab / pill bar implementations
            if any(term in l.lower() for term in ['tabbar', 'tabcontroller', 'tab(', '_buildtab', 'filterpill', 'chip', 'dropdown', 'popupmenu']):
                print(f"[{rel}:{i+1}] {l.strip()}")
