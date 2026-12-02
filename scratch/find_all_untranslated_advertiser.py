# scratch/find_all_untranslated_advertiser.py
import os
import re

adv_dir = 'lib/app/modules/roles/advertiser'

# We want to identify:
# 1. Tab bars & segmented buttons
# 2. Dropdown buttons & menu items
# 3. Filter chips & preset buttons
# 4. Status chips / category selectors
# 5. Raw strings in widgets

results = {
    'tab_bars': [],
    'dropdown_items': [],
    'filter_chips_presets': [],
    'hardcoded_lists': [],
    'raw_ui_strings': [],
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

            # Tab bars
            if 'tab' in s.lower() and ('_buildtab' in s.lower() or 'tabbutton' in s.lower() or 'tabbar' in s.lower()):
                for m in re.finditer(r"['\"]([A-Z][a-zA-Z0-9\s&/\-_]+)['\"]", s):
                    val = m.group(1).strip()
                    if not val.endswith('.tr') and len(val) > 2 and not val.startswith('0x'):
                        results['tab_bars'].append((rel, idx, val, s))

            # Dropdown items
            if 'dropdown' in s.lower() or 'popupmenu' in s.lower():
                for m in re.finditer(r"child:\s*Text\(\s*['\"]([^'\"]+)['\"]", s):
                    val = m.group(1).strip()
                    if not val.endswith('.tr') and len(val) > 1:
                        results['dropdown_items'].append((rel, idx, val, s))

            # Preset buttons / chips (e.g. Daily, Weekdays, etc.)
            if any(k in s.lower() for k in ['preset', 'filterchip', 'choicechip', 'actionchip']):
                for m in re.finditer(r"['\"]([A-Z][a-zA-Z0-9\s&/\-_]+)['\"]", s):
                    val = m.group(1).strip()
                    if not val.endswith('.tr') and len(val) > 2:
                        results['filter_chips_presets'].append((rel, idx, val, s))

            # Hardcoded list definitions: final/const [...]
            list_match = re.search(r'(?:final|const)\s+(?:List<String>|List<Map>)?\s*(\w+)\s*=\s*(?:const\s*)?\[([^\]]+)\]', s)
            if list_match:
                var_name = list_match.group(1)
                items_str = list_match.group(2)
                raw_items = re.findall(r"['\"]([A-Z][a-zA-Z0-9\s&/\-_]+)['\"]", items_str)
                if raw_items:
                    results['hardcoded_lists'].append((rel, idx, var_name, raw_items))

print("=== 1. TAB BARS ===")
seen = set()
for r in results['tab_bars']:
    if (r[0], r[2]) not in seen:
        seen.add((r[0], r[2]))
        print(f"[{r[0]}:{r[1]}] '{r[2]}' -> {r[3]}")

print("\n=== 2. DROPDOWN ITEMS ===")
seen = set()
for r in results['dropdown_items']:
    if (r[0], r[2]) not in seen:
        seen.add((r[0], r[2]))
        print(f"[{r[0]}:{r[1]}] '{r[2]}' -> {r[3]}")

print("\n=== 3. FILTER CHIPS & PRESETS ===")
seen = set()
for r in results['filter_chips_presets']:
    if (r[0], r[2]) not in seen:
        seen.add((r[0], r[2]))
        print(f"[{r[0]}:{r[1]}] '{r[2]}' -> {r[3]}")

print("\n=== 4. HARDCODED LISTS ===")
for r in results['hardcoded_lists']:
    print(f"[{r[0]}:{r[1]}] {r[2]} = {r[3]}")
