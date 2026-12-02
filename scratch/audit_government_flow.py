import os
import re

gov_dir = 'lib/app/modules/roles/government'

# Regex for Text("...") without .tr
text_pattern = re.compile(r'''Text\(\s*(['"])(.*?)\1\s*[,)]''')
# Regex for any .tr
tr_pattern = re.compile(r'''(['"])([a-zA-Z0-9_\.]+)\1\.tr''')
# Regex for snackbars or dialogs with hardcoded text
snackbar_pattern = re.compile(r'''(Get\.snackbar|showCustomSnackbar|Get\.defaultDialog|AlertDialog)\s*\(\s*(['"])(.*?)\2''')

hardcoded_findings = []
tr_keys_used = set()

for root, dirs, files in os.walk(gov_dir):
    for f in sorted(files):
        if not f.endswith('.dart'):
            continue
        p = os.path.join(root, f)
        rel_p = os.path.relpath(p, start='lib/app/modules/roles/government')
        with open(p, 'r', encoding='utf-8') as file:
            lines = file.readlines()

        for line_no, line in enumerate(lines, 1):
            s_line = line.strip()
            # check tr keys
            for m in tr_pattern.finditer(line):
                tr_keys_used.add(m.group(2))

            # ignore comments
            if s_line.startswith('//') or s_line.startswith('/*') or s_line.startswith('*'):
                continue

            # check Text('...')
            for m in text_pattern.finditer(line):
                txt = m.group(2)
                # Ignore if followed by .tr (though regex checks [,)])
                if '.tr' not in line[m.end(2):m.end(2)+10]:
                    # Ignore single characters, empty, numbers, symbols, variable interpolations without letters
                    if txt and not txt.startswith('$') and any(c.isalpha() for c in txt) and len(txt) > 1:
                        # Exclude icons, fonts, common technical strings
                        if txt not in ['UTC', 'AM', 'PM', 'N/A', 'NA', '₹', 'km/h', 'km', 'kg', 'MB', 'GB', 'KB', 'PNG', 'JPG', 'PDF', 'CSV', 'JSON']:
                            hardcoded_findings.append((rel_p, line_no, 'Text', txt, s_line))

            # check hints and labels: hintText: '...', labelText: '...', title: '...'
            for prop in ['hintText', 'labelText', 'title', 'subtitle', 'message', 'label']:
                prop_match = re.search(rf'''{prop}\s*:\s*(['"])(.*?)\1''', line)
                if prop_match:
                    txt = prop_match.group(2)
                    if '.tr' not in line[prop_match.end(2):prop_match.end(2)+10]:
                        if txt and not txt.startswith('$') and any(c.isalpha() for c in txt) and len(txt) > 1:
                            if txt not in ['UTC', 'AM', 'PM', 'N/A']:
                                hardcoded_findings.append((rel_p, line_no, prop, txt, s_line))

print(f"Total .tr keys used in Government module: {len(tr_keys_used)}")
print(f"Total potential hardcoded texts found: {len(hardcoded_findings)}")

# Group by file
by_file = {}
for rel_p, line_no, kind, txt, raw in hardcoded_findings:
    if rel_p not in by_file:
        by_file[rel_p] = []
    by_file[rel_p].append((line_no, kind, txt, raw))

for rel_p, items in sorted(by_file.items()):
    print(f"\n=== {rel_p} ({len(items)} items) ===")
    for line_no, kind, txt, raw in items[:15]:
        print(f"  Line {line_no} [{kind}]: {txt}")
    if len(items) > 15:
        print(f"  ... and {len(items) - 15} more")
