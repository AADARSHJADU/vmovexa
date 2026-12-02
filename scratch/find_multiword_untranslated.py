import os, re

base_dir = "lib/app/modules/roles/government"

# Find any string literal with 2 or more English words that does not have .tr
# e.g. 'Hello world', "Some text here"
re_words = re.compile(r'[\'\"]([A-Z][a-z]+(?:\s+[a-z0-9A-Z]+)+)[\'\"]')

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
            for m in re_words.finditer(line):
                val = m.group(1).strip()
                end_pos = m.end()
                rest = line[end_pos:end_pos+10]
                if '.tr' not in rest:
                    # filter out known Dart/Flutter properties, URLs, route names, constants
                    if not val.startswith('AppColors') and not val.startswith('Colors'):
                        results.append((f, idx+1, val, l))

print(f"Total multi-word untranslated matches: {len(results)}")
for f, line_no, val, l in results:
    print(f"{f}:{line_no} -> {val}  | line: {l[:70]}")
