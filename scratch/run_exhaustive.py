import os, re

base_dir = "lib/app/modules/roles/government"
pattern_raw_text = re.compile(r'Text\(\s*[\'\"]([^\'\"]+)[\'\"]')
pattern_interp = re.compile(r'Text\(\s*[\'\"](.*?\$.*?)[\'\"]')
pattern_tooltip = re.compile(r'tooltip:\s*[\'\"]([^\'\"]+)[\'\"]')
pattern_hint = re.compile(r'hintText:\s*[\'\"]([^\'\"]+)[\'\"]')
pattern_label = re.compile(r'labelText:\s*[\'\"]([^\'\"]+)[\'\"]')

results = []

for root, _, files in os.walk(base_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        filepath = os.path.join(root, f)
        with open(filepath, 'r', encoding='utf-8') as fp:
            lines = fp.readlines()
        for idx, line in enumerate(lines):
            l = line.strip()
            if l.startswith('//'):
                continue
            # check raw text
            for m in pattern_raw_text.finditer(line):
                val = m.group(1).strip()
                # Check if followed by .tr
                end_pos = m.end()
                rest = line[end_pos:end_pos+10]
                if '.tr' not in rest and any(c.isalpha() for c in val):
                    # ignore some formatters/placeholders
                    if val not in ['·', '-', ':', '/', '+', '|', 'x', 'vs']:
                        results.append((f, idx+1, 'Raw Text', val, line.strip()))
            for m in pattern_interp.finditer(line):
                val = m.group(1).strip()
                if '.tr' not in line and any(c.isalpha() for c in val):
                    results.append((f, idx+1, 'Interp Text', val, line.strip()))
            for m in pattern_tooltip.finditer(line):
                val = m.group(1).strip()
                if '.tr' not in line and any(c.isalpha() for c in val):
                    results.append((f, idx+1, 'Tooltip', val, line.strip()))
            for m in pattern_hint.finditer(line):
                val = m.group(1).strip()
                if '.tr' not in line and any(c.isalpha() for c in val):
                    results.append((f, idx+1, 'HintText', val, line.strip()))
            for m in pattern_label.finditer(line):
                val = m.group(1).strip()
                if '.tr' not in line and any(c.isalpha() for c in val):
                    results.append((f, idx+1, 'LabelText', val, line.strip()))

# Remove duplicates while preserving order
seen = set()
unique_results = []
for r in results:
    key = (r[0], r[1], r[2], r[3])
    if key not in seen:
        seen.add(key)
        unique_results.append(r)

for r in unique_results:
    print(f"{r[0]}:{r[1]} [{r[2]}] -> {r[3]}")
print(f"Total findings: {len(unique_results)}")
