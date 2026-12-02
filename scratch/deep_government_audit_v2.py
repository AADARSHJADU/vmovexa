import os, re

base_dir = "lib/app/modules/roles/government"

# Regexes
re_text = re.compile(r'(?:Text|TextSpan)\s*\(\s*[\'\"]([^\'\"]+)[\'\"]')
re_interp = re.compile(r'(?:Text|TextSpan)\s*\(\s*[\'\"]([^\"\']*\$[^\"\']*)[\'\"]')
re_tooltip = re.compile(r'tooltip:\s*[\'\"]([^\'\"]+)[\'\"]')
re_hint = re.compile(r'hintText:\s*[\'\"]([^\'\"]+)[\'\"]')
re_label = re.compile(r'labelText:\s*[\'\"]([^\'\"]+)[\'\"]')
re_helper = re.compile(r'helperText:\s*[\'\"]([^\'\"]+)[\'\"]')
re_error = re.compile(r'errorText:\s*[\'\"]([^\'\"]+)[\'\"]')
re_snackbar = re.compile(r'Get\.snackbar\s*\(\s*[\'\"]([^\'\"]+)[\'\"]\s*,\s*[\'\"]([^\'\"]+)[\'\"]')
re_fallback = re.compile(r'\?\?\s*[\'\"]([^\'\"]+)[\'\"]')

findings = []

for root, _, files in os.walk(base_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        filepath = os.path.join(root, f)
        with open(filepath, 'r', encoding='utf-8') as fp:
            lines = fp.readlines()
        for idx, line in enumerate(lines):
            l = line.strip()
            if l.startswith('//') or l.startswith('import ') or l.startswith('export '):
                continue

            # 1. Text('...') without .tr
            for m in re_text.finditer(line):
                val = m.group(1).strip()
                end_pos = m.end()
                rest = line[end_pos:end_pos+10]
                if '.tr' not in rest and any(c.isalpha() for c in val):
                    # ignore single chars, formatters, routes, keys
                    if val not in ['·', '-', ':', '/', '+', '|', 'x', 'vs', 'N/A', 'NA']:
                        if not val.startswith('/') and not val.startswith('http'):
                            findings.append((f, idx+1, 'Text', val, l))

            # 2. Text('... $var ...') without .tr
            for m in re_interp.finditer(line):
                val = m.group(1).strip()
                if '.tr' not in line and any(c.isalpha() for c in val):
                    findings.append((f, idx+1, 'Interp Text', val, l))

            # 3. tooltip: '...' without .tr
            for m in re_tooltip.finditer(line):
                val = m.group(1).strip()
                if '.tr' not in line[m.end():m.end()+10] and any(c.isalpha() for c in val):
                    findings.append((f, idx+1, 'Tooltip', val, l))

            # 4. hintText: '...' without .tr
            for m in re_hint.finditer(line):
                val = m.group(1).strip()
                if '.tr' not in line[m.end():m.end()+10] and any(c.isalpha() for c in val):
                    # exclude pure email/url example domains
                    if '@' not in val and not val.startswith('http'):
                        findings.append((f, idx+1, 'HintText', val, l))

            # 5. labelText: '...' without .tr
            for m in re_label.finditer(line):
                val = m.group(1).strip()
                if '.tr' not in line[m.end():m.end()+10] and any(c.isalpha() for c in val):
                    findings.append((f, idx+1, 'LabelText', val, l))

            # 6. helperText: '...' without .tr
            for m in re_helper.finditer(line):
                val = m.group(1).strip()
                if '.tr' not in line[m.end():m.end()+10] and any(c.isalpha() for c in val):
                    findings.append((f, idx+1, 'HelperText', val, l))

            # 7. errorText: '...' without .tr
            for m in re_error.finditer(line):
                val = m.group(1).strip()
                if '.tr' not in line[m.end():m.end()+10] and any(c.isalpha() for c in val):
                    findings.append((f, idx+1, 'ErrorText', val, l))

            # 8. Get.snackbar('...', '...') without .tr
            for m in re_snackbar.finditer(line):
                title, msg = m.group(1), m.group(2)
                if '.tr' not in line:
                    findings.append((f, idx+1, 'Snackbar', f'{title} -> {msg}', l))

            # 9. ?? 'Fallback' without .tr
            for m in re_fallback.finditer(line):
                val = m.group(1).strip()
                end_pos = m.end()
                rest = line[end_pos:end_pos+10]
                if '.tr' not in rest and any(c.isalpha() for c in val):
                    if val not in ['0', '1', 'true', 'false', 'N/A', 'NA', 'none', 'unknown', 'pending', 'active', 'inactive', 'open', 'closed']:
                        findings.append((f, idx+1, 'Fallback ??', val, l))

# Deduplicate
seen = set()
unique_findings = []
for item in findings:
    k = (item[0], item[1], item[2], item[3])
    if k not in seen:
        seen.add(k)
        unique_findings.append(item)

print(f"Total findings: {len(unique_findings)}")
for f, line, kind, val, full in unique_findings:
    print(f"{f}:{line} [{kind}] -> {val}")
