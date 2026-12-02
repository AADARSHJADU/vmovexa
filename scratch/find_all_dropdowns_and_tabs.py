# scratch/find_all_dropdowns_and_tabs.py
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
            content = file.read()
            lines = content.splitlines()

        for idx, line in enumerate(lines, 1):
            s = line.strip()
            # check DropdownButton
            if 'dropdownbutton<' in s.lower() or 'dropdownbuttonhideunderline' in s.lower():
                print(f"Dropdown at [{rel}:{idx}]: {s}")
            # check PopupMenuButton
            if 'popupmenubutton<' in s.lower() or 'popupmenubutton(' in s.lower():
                print(f"PopupMenu at [{rel}:{idx}]: {s}")
            # check TabBar or TabController
            if 'tabbar(' in s.lower() or 'tabcontroller' in s.lower() or 'tab(' in s.lower():
                if not s.startswith('//'):
                    print(f"TabBar at [{rel}:{idx}]: {s}")
