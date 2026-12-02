import os, re

base_dir = "lib/app/modules/roles/government"

re_hint_any = re.compile(r'\b(?:hint|hintText)\s*:\s*[\'\"]([^\'\"]+)[\'\"]')

for root, _, files in os.walk(base_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        p = os.path.join(root, f)
        with open(p, 'r', encoding='utf-8') as fp:
            lines = fp.readlines()
        for idx, line in enumerate(lines):
            l = line.strip()
            if l.startswith('//'):
                continue
            for m in re_hint_any.finditer(line):
                val = m.group(1).strip()
                end_pos = m.end()
                rest = line[end_pos:end_pos+10]
                if '.tr' not in rest and any(c.isalpha() for c in val):
                    # ignore email / URL examples
                    if '@' not in val and not val.startswith('http') and not val.startswith('+'):
                        print(f"{f}:{idx+1} [Hint] -> {val}")
