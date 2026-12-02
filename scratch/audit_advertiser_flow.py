import os, re

base_dir = "lib/app/modules/roles/advertiser"
locales_dir = "lib/app/translations/locales"
locales = ['en_us', 'hi_in', 'bn_in', 'te_in', 'mr_in', 'ta_in', 'gu_in', 'kn_in', 'ml_in', 'pa_in']

# 1. Collect all .tr keys used in advertiser flow
tr_pattern = re.compile(r'[\'\"]([a-zA-Z0-9_\.\-]+)[\'\"]\.tr')
tr_params_pattern = re.compile(r'[\'\"]([a-zA-Z0-9_\.\-]+)[\'\"]\.trParams')

used_tr_keys = set()
files_list = []

for root, _, files in os.walk(base_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        filepath = os.path.join(root, f)
        files_list.append(filepath)
        with open(filepath, 'r', encoding='utf-8') as fp:
            content = fp.read()
        for k in tr_pattern.findall(content):
            used_tr_keys.add(k)
        for k in tr_params_pattern.findall(content):
            used_tr_keys.add(k)

print(f"Total Dart files in advertiser flow: {len(files_list)}")
print(f"Total unique .tr keys used in advertiser flow: {len(used_tr_keys)}")

# 2. Check each locale file for missing keys
print("\n=== LOCALE MISSING KEYS CHECK ===")
for loc in locales:
    loc_file = os.path.join(locales_dir, f"{loc}.dart")
    with open(loc_file, 'r', encoding='utf-8') as fp:
        loc_content = fp.read()
    missing = []
    for k in used_tr_keys:
        if f"'{k}'" not in loc_content and f'"{k}"' not in loc_content:
            missing.append(k)
    print(f"Locale {loc}: {len(missing)} missing keys out of {len(used_tr_keys)}")
    if missing and len(missing) <= 15:
        print(f"   Missing sample: {missing}")

# 3. Scan for untranslated strings in UI
print("\n=== SCANNING FOR UNTRANSLATED STRINGS IN ADVERTISER FLOW ===")

re_text = re.compile(r'(?:Text|TextSpan)\s*\(\s*(?:const\s+)?[\'\"]([^\'\"]+)[\'\"]')
re_interp = re.compile(r'(?:Text|TextSpan)\s*\(\s*[\'\"]([^\"\']*\$[^\"\']*)[\'\"]')
re_props = re.compile(r'\b(tooltip|hintText|labelText|helperText|errorText|prefixText|suffixText|title|subtitle|label|message|headerText)\s*:\s*(?:const\s+)?[\'\"]([^\'\"]+)[\'\"]')
re_snackbar = re.compile(r'Get\.snackbar\s*\(\s*([^\n,]+)\s*,\s*([^\n,]+)')
re_fallback = re.compile(r'\?\?\s*[\'\"]([^\'\"]+)[\'\"]')

findings = []

for filepath in files_list:
    fname = os.path.basename(filepath)
    with open(filepath, 'r', encoding='utf-8') as fp:
        lines = fp.readlines()

    for idx, line in enumerate(lines):
        l = line.strip()
        if l.startswith('//') or l.startswith('import ') or l.startswith('export '):
            continue

        # Text('...')
        for m in re_text.finditer(line):
            val = m.group(1).strip()
            end_pos = m.end()
            rest = line[end_pos:end_pos+15]
            if '.tr' not in rest and any(c.isalpha() for c in val):
                if val not in ['·', '-', ':', '/', '+', '|', 'x', 'vs', 'N/A', 'NA', 'none', 'null']:
                    if not val.startswith('/') and not val.startswith('http') and not val.startswith('assets/'):
                        findings.append((fname, idx+1, 'Text', val, l))

        # Text('... $var ...')
        for m in re_interp.finditer(line):
            val = m.group(1).strip()
            if '.tr' not in line and any(c.isalpha() for c in val):
                clean = re.sub(r'[₹\$\{\}\.\(\)\d\s\:\,\_\-\+\·\/\%\<\>\|\=\!]', '', val)
                if len(clean) > 2 and not clean.startswith('controller') and not clean.startswith('item') and not clean.startswith('data'):
                    findings.append((fname, idx+1, 'Interp Text', val, l))

        # UI Props
        for m in re_props.finditer(line):
            prop = m.group(1)
            val = m.group(2).strip()
            end_pos = m.end()
            rest = line[end_pos:end_pos+15]
            if '.tr' not in rest and any(c.isalpha() for c in val):
                if '@' not in val and not val.startswith('/') and not val.startswith('http') and not val.startswith('assets/'):
                    if val not in ['id', 'name', 'type', 'key', 'value', 'status', 'email', 'phone', 'url']:
                        findings.append((fname, idx+1, f'Prop:{prop}', val, l))

        # Snackbars
        for m in re_snackbar.finditer(line):
            a1, a2 = m.group(1).strip(), m.group(2).strip()
            if (a1.startswith("'") or a1.startswith('"')) and '.tr' not in a1:
                findings.append((fname, idx+1, 'Snackbar:Title', a1, l))
            if (a2.startswith("'") or a2.startswith('"')) and '.tr' not in a2:
                findings.append((fname, idx+1, 'Snackbar:Msg', a2, l))

        # Fallbacks
        for m in re_fallback.finditer(line):
            val = m.group(1).strip()
            end_pos = m.end()
            rest = line[end_pos:end_pos+15]
            if '.tr' not in rest and any(c.isalpha() for c in val):
                if val not in ['0', '1', 'true', 'false', 'N/A', 'NA', 'none', 'unknown', 'pending', 'active', 'inactive', 'open', 'closed', '']:
                    if not val.startswith('assets/') and not val.startswith('http') and not val.startswith('/'):
                        findings.append((fname, idx+1, 'Fallback ??', val, l))

# Deduplicate
seen = set()
unique_findings = []
for item in findings:
    k = (item[0], item[1], item[2], item[3])
    if k not in seen:
        seen.add(k)
        unique_findings.append(item)

print(f"Total raw UI findings: {len(unique_findings)}")
for f, l, kind, val, full in unique_findings:
    print(f"{f}:{l} [{kind}] -> {val}")
