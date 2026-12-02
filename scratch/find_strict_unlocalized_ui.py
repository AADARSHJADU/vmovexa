import os
import re

adv_dir = 'lib/app/modules/roles/advertiser'

findings = []

for root, dirs, files in os.walk(adv_dir):
    for fname in sorted(files):
        if not fname.endswith('.dart'):
            continue
        fpath = os.path.join(root, fname).replace('\\', '/')
        with open(fpath, 'r', encoding='utf-8') as f:
            lines = f.readlines()
            
        for idx, line in enumerate(lines, 1):
            s = line.strip()
            if s.startswith('//') or s.startswith('/*') or s.startswith('*'):
                continue
                
            # 1. Text widget with hardcoded literal: Text('Some text'...) but not Text('key'.tr...) or Text(var)
            # Match Text('...') or Text("...")
            for m in re.finditer(r'''\bText\(\s*(?:const\s+)?['"]([^'"]+)['"]\s*(?:\)|,)''', line):
                val = m.group(1).strip()
                # Check if it has .tr right after
                # In line, see where the match ends
                end_pos = m.end()
                rest = line[end_pos-1:end_pos+10]
                if '.tr' not in rest and not re.match(r'^(₹|\$|\/|\-|\:|\.|\,|\•|\·|\—|\s|[0-9]+)+$', val):
                    # Check if val is user text
                    if any(c.isalpha() for c in val):
                        findings.append((fpath, idx, "Text('...') without .tr", val, s))
                        
            # 2. TextSpan(text: '...') without .tr
            for m in re.finditer(r'''\bTextSpan\(\s*text:\s*['"]([^'"]+)['"]\s*(?:\)|,)''', line):
                val = m.group(1).strip()
                end_pos = m.end()
                rest = line[end_pos-1:end_pos+10]
                if '.tr' not in rest and any(c.isalpha() for c in val):
                    findings.append((fpath, idx, "TextSpan(text: '...') without .tr", val, s))
                    
            # 3. hintText: '...' or labelText: '...' without .tr
            for m in re.finditer(r'''\b(hintText|labelText|helperText|tooltip):\s*['"]([^'"]+)['"]\s*(?:\)|,)''', line):
                kind = m.group(1)
                val = m.group(2).strip()
                end_pos = m.end()
                rest = line[end_pos-1:end_pos+10]
                if '.tr' not in rest and any(c.isalpha() for c in val):
                    findings.append((fpath, idx, f"{kind} without .tr", val, s))
                    
            # 4. Get.snackbar('title', 'message') without .tr
            if 'Get.snackbar(' in line:
                # Check arguments
                # e.g. Get.snackbar('Error', 'Failed to do xyz')
                m_snack = re.search(r'''Get\.snackbar\(\s*['"]([^'"]+)['"]\s*,\s*['"]([^'"]+)['"]''', line)
                if m_snack:
                    t, msg = m_snack.group(1), m_snack.group(2)
                    if '.tr' not in line:
                        findings.append((fpath, idx, "Get.snackbar with raw string", f"title: '{t}', msg: '{msg}'", s))

            # 5. Fallback in Text widget: Text(something ?? 'Fallback Text')
            m_fb = re.search(r'''\bText\([^,\)]+\?\?\s*['"]([^'"]+)['"]''', line)
            if m_fb:
                val = m_fb.group(1).strip()
                # Check if followed by .tr
                end_idx = line.find(m_fb.group(0)) + len(m_fb.group(0))
                rest = line[end_idx:end_idx+10]
                if '.tr' not in rest and any(c.isalpha() for c in val) and not val.startswith('http'):
                    if val not in ['NA', 'N/A', '—', '-']:
                        findings.append((fpath, idx, "Text fallback ?? '...' without .tr", val, s))

print(f"Total strict UI findings: {len(findings)}")
for fpath, lno, kind, val, snippet in findings:
    print(f"[{fpath}:{lno}] {kind} -> \"{val}\"")
    print(f"   Code: {snippet}")
