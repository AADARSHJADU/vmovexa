with open('lib/app/modules/roles/government/compliance_reports/views/gov_compliance_reports_view.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

import re
print(f"Total lines in compliance_reports view: {len(lines)}")
for i, l in enumerate(lines, 1):
    s = l.strip()
    if s.startswith('//') or s.startswith('/*'): continue
    
    # check for DropdownMenuItem, hardcoded Text, etc.
    m_dd = re.findall(r'''DropdownMenuItem.*?child:\s*Text\(\s*(['"])(.*?)\1''', l)
    for q, t in m_dd:
        if '.tr' not in l:
            print(f"Line {i} Dropdown: {t} --> {s}")
    
    m_texts = re.findall(r'''Text\(\s*(['"])(.*?)\1''', l)
    for q, t in m_texts:
        if '.tr' not in l and len(t) > 1 and any(c.isalpha() for c in t) and not t.startswith('$'):
            if t not in ['UTC', 'AM', 'PM', 'N/A', '₹', 'km/h', 'km', 'kg', 'MB', 'GB', 'KB', 'PNG', 'JPG', 'PDF', 'CSV']:
                print(f"Line {i} Text: {t} --> {s}")
