import os
import re

adv_dir = 'lib/app/modules/roles/advertiser'

def check_view_file(fpath):
    with open(fpath, 'r', encoding='utf-8') as f:
        lines = f.readlines()

    findings = []
    for lno, line in enumerate(lines, 1):
        s = line.strip()
        if s.startswith('//') or s.startswith('/*') or s.startswith('*'):
            continue
        if s.startswith('import ') or s.startswith('export '):
            continue
            
        # 1. Text('...') without .tr
        # regex for Text('xyz') or Text("xyz")
        for m in re.finditer(r'''(?<!\w)Text\(\s*(?:const\s+)?(['"])(.*?)\1(?!\s*\.\s*tr)''', line):
            val = m.group(2).strip()
            # ignore numbers, symbols, spaces, separators, formatting
            if not any(c.isalpha() for c in val):
                continue
            if val in ['monospace', 'NA', 'N/A', 'VMOVEXA']:
                continue
            if val.startswith('http') or val.startswith('assets/'):
                continue
            findings.append((lno, "Text('...')", val, s))

        # 2. TextSpan(text: '...') without .tr
        for m in re.finditer(r'''TextSpan\([^)]*?text:\s*(['"])(.*?)\1(?!\s*\.\s*tr)''', line):
            val = m.group(2).strip()
            if any(c.isalpha() for c in val):
                findings.append((lno, "TextSpan(text: '...')", val, s))

        # 3. Form input hints, labels, errors
        for m in re.finditer(r'''\b(hintText|labelText|helperText|errorText|tooltip):\s*(['"])(.*?)\2(?!\s*\.\s*tr)''', line):
            kind, val = m.group(1), m.group(3).strip()
            if any(c.isalpha() for c in val) and not val.startswith('http'):
                findings.append((lno, f"{kind}: '...'", val, s))

        # 4. Fallback strings: ?? 'Some String' inside widgets
        for m in re.finditer(r'''\?\?\s*(['"])(.*?)\1(?!\s*\.\s*tr)''', line):
            val = m.group(2).strip()
            if any(c.isalpha() for c in val) and ' ' in val and not val.startswith('http'):
                findings.append((lno, "?? 'fallback string'", val, s))

        # 5. Dialogs or bottomsheet titles/contents
        for m in re.finditer(r'''\b(title|content|message|label):\s*(['"])(.*?)\2(?!\s*\.\s*tr)''', line):
            field, val = m.group(1), m.group(3).strip()
            if any(c.isalpha() for c in val) and ' ' in val:
                findings.append((lno, f"{field}: '...'", val, s))

    return findings

view_files = []
for root, dirs, files in os.walk(adv_dir):
    for f in files:
        if ('view' in f or 'widget' in f or 'picker' in f) and f.endswith('.dart'):
            view_files.append(os.path.join(root, f).replace('\\', '/'))

print(f"Checking {len(view_files)} views/widgets...")
all_view_findings = {}
for vp in sorted(view_files):
    f_res = check_view_file(vp)
    if f_res:
        all_view_findings[vp] = f_res

print(f"\nTotal views with findings: {len(all_view_findings)}")
for vp, items in all_view_findings.items():
    print(f"\n🔍 {vp} ({len(items)} findings):")
    for lno, kind, val, snip in items:
        print(f"  Line {lno:4d}: [{kind}] \"{val}\"")
        print(f"        Code: {snip[:110]}")
