with open('lib/app/modules/roles/government/dashboard/views/government_dashboard_view.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

import re
print(f"Total lines in dashboard view: {len(lines)}")
for i, l in enumerate(lines, 1):
    s = l.strip()
    if s.startswith('//') or s.startswith('/*'): continue
    
    # check for hardcoded strings
    m_texts = re.findall(r'''Text\(\s*(['"])(.*?)\1''', l)
    for q, t in m_texts:
        if '.tr' not in l and len(t) > 1 and any(c.isalpha() for c in t) and not t.startswith('$'):
            if t not in ['UTC', 'AM', 'PM', 'N/A', '₹', 'km/h', 'km', 'kg', 'MB', 'GB', 'KB', 'PNG', 'JPG', 'PDF']:
                print(f"Line {i} Text: {t}  -->  {s}")

    for prop in ['hintText', 'labelText', 'title', 'subtitle', 'tooltip']:
        m_prop = re.findall(rf'''{prop}\s*:\s*(['"])(.*?)\1''', l)
        for q, t in m_prop:
            if '.tr' not in l and len(t) > 1 and any(c.isalpha() for c in t) and not t.startswith('$'):
                print(f"Line {i} {prop}: {t}  -->  {s}")
