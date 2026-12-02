import os, re

base_dir = "lib/app/modules/roles/government"

# Patterns to scan
# 1. Text or TextSpan
pat_text = re.compile(r'(?:Text|TextSpan)\s*\(\s*(?:const\s+)?[\'\"]([^\'\"]+)[\'\"]')
pat_text_interp = re.compile(r'(?:Text|TextSpan)\s*\(\s*[\'\"]([^\"\']*\$[^\"\']*)[\'\"]')

# 2. UI widget properties that take strings
pat_ui_props = re.compile(r'\b(tooltip|hintText|labelText|helperText|errorText|prefixText|suffixText|title|subtitle|label|message|headerText)\s*:\s*(?:const\s+)?[\'\"]([^\'\"]+)[\'\"]')

# 3. Fallbacks
pat_fallback = re.compile(r'\?\?\s*[\'\"]([^\'\"]+)[\'\"]')

# 4. Ternaries with strings: ? '...' : '...'
pat_ternary = re.compile(r'\?\s*[\'\"]([A-Za-z0-9\s,\-\./]+)[\'\"]\s*:\s*[\'\"]([A-Za-z0-9\s,\-\./]+)[\'\"]')

# 5. Lists of strings: ['Foo', 'Bar']
pat_string_list = re.compile(r'\[\s*[\'\"]([A-Za-z0-9\s,\-\./]+)[\'\"](?:\s*,\s*[\'\"]([A-Za-z0-9\s,\-\./]+)[\'\"])+\s*\]')

results = []

for root, _, files in os.walk(base_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        p = os.path.join(root, f)
        with open(p, 'r', encoding='utf-8') as fp:
            lines = fp.readlines()

        for idx, line in enumerate(lines):
            l = line.strip()
            if l.startswith('//') or l.startswith('import ') or l.startswith('export '):
                continue

            # 1. Text('...')
            for m in pat_text.finditer(line):
                val = m.group(1).strip()
                # Check if followed by .tr
                end_pos = m.end()
                rest = line[end_pos:end_pos+15]
                if '.tr' not in rest and any(c.isalpha() for c in val):
                    # ignore routes, assets, formatters
                    if val not in ['·', '-', ':', '/', '+', '|', 'x', 'vs', 'N/A', 'NA', 'none']:
                        if not val.startswith('/') and not val.startswith('http') and not val.startswith('assets/'):
                            results.append((f, idx+1, 'Text', val, l))

            # 2. Text('... $var ...')
            for m in pat_text_interp.finditer(line):
                val = m.group(1).strip()
                if '.tr' not in line and any(c.isalpha() for c in val):
                    # ignore pure currency/number interpolations like ₹${amount}
                    clean = re.sub(r'[₹\$\{\}\.\(\)\d\s\:\,\_\-\+\·\/\%\<\>\|\=\!]', '', val)
                    if len(clean) > 2 and not clean.startswith('controller') and not clean.startswith('item') and not clean.startswith('data'):
                        results.append((f, idx+1, 'Interp Text', val, l))

            # 3. UI Props
            for m in pat_ui_props.finditer(line):
                prop_name = m.group(1)
                val = m.group(2).strip()
                end_pos = m.end()
                rest = line[end_pos:end_pos+15]
                if '.tr' not in rest and any(c.isalpha() for c in val):
                    if '@' not in val and not val.startswith('/') and not val.startswith('http') and not val.startswith('assets/'):
                        if val not in ['id', 'name', 'type', 'key', 'value', 'status', 'email', 'phone']:
                            results.append((f, idx+1, f'Prop:{prop_name}', val, l))

            # 4. Fallbacks ?? '...'
            for m in pat_fallback.finditer(line):
                val = m.group(1).strip()
                end_pos = m.end()
                rest = line[end_pos:end_pos+15]
                if '.tr' not in rest and any(c.isalpha() for c in val):
                    if val not in ['0', '1', 'true', 'false', 'N/A', 'NA', 'none', 'unknown', 'pending', 'active', 'inactive', 'open', 'closed', '']:
                        if not val.startswith('assets/') and not val.startswith('http') and not val.startswith('/'):
                            results.append((f, idx+1, 'Fallback ??', val, l))

            # 5. Ternaries ? 'A' : 'B'
            for m in pat_ternary.finditer(line):
                valA = m.group(1).strip()
                valB = m.group(2).strip()
                if '.tr' not in line and (any(c.isalpha() for c in valA) or any(c.isalpha() for c in valB)):
                    if valA not in ['true', 'false', '0', '1', ''] and valB not in ['true', 'false', '0', '1', '']:
                        if not valA.startswith('assets/') and not valA.startswith('#'):
                            results.append((f, idx+1, 'Ternary', f'{valA} : {valB}', l))

# Deduplicate
seen = set()
unique_results = []
for r in results:
    k = (r[0], r[1], r[2], r[3])
    if k not in seen:
        seen.add(k)
        unique_results.append(r)

print(f"Total findings: {len(unique_results)}")
for f, l, kind, val, full in unique_results:
    print(f"{f}:{l} [{kind}] -> {val}")
