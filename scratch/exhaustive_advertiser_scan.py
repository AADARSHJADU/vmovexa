# scratch/exhaustive_advertiser_scan.py
import os
import re

adv_dir = 'lib/app/modules/roles/advertiser'

report = {
    'tab_bars': [],
    'dropdowns': [],
    'static_lists_and_chips': [],
    'raw_texts_in_widgets': [],
    'dialog_and_sheet_texts': [],
}

for root, _, files in os.walk(adv_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        filepath = os.path.join(root, f)
        rel = os.path.relpath(filepath, adv_dir)
        with open(filepath, 'r', encoding='utf-8') as file:
            lines = file.readlines()

        for idx, line in enumerate(lines, 1):
            s = line.strip()
            if s.startswith('//') or s.startswith('/*') or s.startswith('*'):
                continue

            # 1. Tab bars
            if any(k in s.lower() for k in ['tabbutton', 'buildtab', 'tabbar', 'tabcontroller', '_buildtab']):
                # Check if there's raw string
                matches = re.findall(r'[\'"]([A-Z][a-zA-Z0-9\s&/\-_]+)[\'"]', s)
                for m in matches:
                    if not m.endswith('.tr') and len(m) > 2:
                        report['tab_bars'].append((rel, idx, m, s))

            # 2. Dropdown
            if any(k in s.lower() for k in ['dropdownbutton', 'dropdownmenuitem', 'popupmenu', 'popupmenuitem']):
                matches = re.findall(r'[\'"]([a-zA-Z0-9\s&/\-_]+)[\'"]', s)
                for m in matches:
                    if not m.endswith('.tr') and len(m) > 2 and not m.startswith('0x'):
                        report['dropdowns'].append((rel, idx, m, s))

            # 3. Static lists
            list_match = re.search(r'(?:final|const)\s+(?:List<String>)?\s*(\w+)\s*=\s*(?:const\s*)?\[([^\]]+)\]', s)
            if list_match:
                var_name = list_match.group(1)
                items_str = list_match.group(2)
                # extract items
                raw_items = re.findall(r'[\'"]([^\'"]+)[\'"]', items_str)
                # If they have alphanumeric words with uppercase
                readable_items = [it for it in raw_items if re.search(r'[A-Z][a-z]', it)]
                if readable_items:
                    report['static_lists_and_chips'].append((rel, idx, var_name, readable_items, s))

            # 4. Raw Text('...')
            # Find all Text('...') or Text("...")
            text_matches = re.finditer(r'Text\(\s*[\'"]([A-Z][a-zA-Z0-9\s,.:;!?&/\-_]+)[\'"]\s*[,)]', s)
            for tm in text_matches:
                t = tm.group(1).strip()
                if not t.endswith('.tr') and len(t) > 2:
                    if f"'{t}'.tr" not in s and f'"{t}".tr' not in s:
                        report['raw_texts_in_widgets'].append((rel, idx, t, s))

print("=== 1. TAB BARS ===")
seen = set()
for r in report['tab_bars']:
    key = (r[0], r[2])
    if key not in seen:
        seen.add(key)
        print(f"[{r[0]}:{r[1]}] Tab label: '{r[2]}' in: {r[3]}")

print("\n=== 2. DROPDOWNS ===")
seen = set()
for r in report['dropdowns']:
    key = (r[0], r[2])
    if key not in seen:
        seen.add(key)
        print(f"[{r[0]}:{r[1]}] Dropdown text: '{r[2]}' in: {r[3]}")

print("\n=== 3. STATIC LISTS & CHIPS ===")
for r in report['static_lists_and_chips']:
    print(f"[{r[0]}:{r[1]}] List {r[2]} = {r[3]}")

print("\n=== 4. RAW TEXTS IN WIDGETS ===")
seen = set()
for r in report['raw_texts_in_widgets']:
    key = (r[0], r[2])
    if key not in seen:
        seen.add(key)
        print(f"[{r[0]}:{r[1]}] Text: '{r[2]}'")
