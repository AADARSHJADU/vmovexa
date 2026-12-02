with open('lib/app/modules/roles/government/billing_invoices/views/gov_billing_invoices_view.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

import re
print(f"Total lines in billing_invoices view: {len(lines)}")
for i, l in enumerate(lines, 1):
    s = l.strip()
    if s.startswith('//') or s.startswith('/*'): continue
    m_texts = re.findall(r'''Text\(\s*(['"])(.*?)\1''', l)
    for q, t in m_texts:
        if '.tr' not in l and len(t) > 1 and any(c.isalpha() for c in t) and not t.startswith('$'):
            if t not in ['UTC', 'AM', 'PM', 'N/A', '₹', 'km/h', 'km', 'kg', 'MB', 'GB', 'KB', 'PNG', 'JPG', 'PDF', 'CSV']:
                print(f"Line {i} Text: {t} --> {s}")
