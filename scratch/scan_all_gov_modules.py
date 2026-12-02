import os
import re

modules = [
    'dashboard',
    'create_campaign',
    'campaign_details',
    'billing_invoices',
    'compliance_reports',
    'goverment_profile',
    'help_support',
]

for mod in modules:
    mod_dir = os.path.join('lib/app/modules/roles/government', mod)
    print(f"\n==========================================")
    print(f"MODULE: {mod}")
    print(f"==========================================")
    for root, dirs, files in os.walk(mod_dir):
        for f in sorted(files):
            if not f.endswith('.dart'):
                continue
            path = os.path.join(root, f)
            with open(path, 'r', encoding='utf-8') as file:
                lines = file.readlines()
            
            # Find string literals in widgets or controller logic
            findings = []
            for i, line in enumerate(lines, 1):
                l = line.strip()
                if l.startswith('//') or l.startswith('/*') or l.startswith('*'):
                    continue
                # Match Text('...', Text("..."
                m_text = re.findall(r'''Text\(\s*(['"])(.*?)\1''', line)
                for q, t in m_text:
                    if '.tr' not in line and len(t) > 1 and any(c.isalpha() for c in t) and not t.startswith('$'):
                        if t not in ['UTC', 'AM', 'PM', 'N/A', 'NA', '₹', 'km/h', 'km', 'kg', 'MB', 'GB', 'KB', 'PNG', 'JPG', 'PDF', 'CSV', 'JSON']:
                            findings.append((i, 'Text', t))

                # Match SnackBar, showToast, title, subtitle, hintText, labelText
                for prop in ['hintText', 'labelText', 'title', 'subtitle', 'message', 'label', 'tooltip']:
                    m_prop = re.findall(rf'''{prop}\s*:\s*(['"])(.*?)\1''', line)
                    for q, t in m_prop:
                        if '.tr' not in line and len(t) > 1 and any(c.isalpha() for c in t) and not t.startswith('$'):
                            findings.append((i, prop, t))

                # Match Get.snackbar
                m_snack = re.findall(r'''Get\.snackbar\(\s*(['"])(.*?)\1\s*,\s*(['"])(.*?)\3''', line)
                for _, title, _, msg in m_snack:
                    if '.tr' not in title:
                        findings.append((i, 'Get.snackbar-title', title))
                    if '.tr' not in msg:
                        findings.append((i, 'Get.snackbar-msg', msg))

            print(f"  File: {f} ({len(findings)} findings)")
            for line_no, kind, val in findings[:10]:
                print(f"    Line {line_no} [{kind}]: {val}")
            if len(findings) > 10:
                print(f"    ... and {len(findings) - 10} more findings")
