import os
import re

adv_dir = 'lib/app/modules/roles/advertiser'

def is_debug_or_internal(line, val):
    val_lower = val.lower()
    # Debug prints
    if 'debugprint' in line.lower() or 'print(' in line.lower():
        return True
    # Routes / arguments
    if 'routes.' in line or 'routename' in line.lower() or 'get.tonamed' in line.lower() or 'arguments:' in line:
        return True
    # Keys / JSON / Map lookups / Headers
    if re.search(r'\[\s*[\'"]' + re.escape(val) + r'[\'"]\s*\]', line):
        return True
    if re.search(r'[\'"]' + re.escape(val) + r'[\'"]\s*:', line) and not any(k in line for k in ['title:', 'subtitle:', 'message:', 'text:', 'label:', 'hintText:', 'labelText:']):
        return True
    # CSV / Export builder internal strings
    if 'csv' in line.lower() and ('buffer.write' in line or 'writeln' in line or '"""' in line or "'''" in line):
        return True
    # File extensions / paths / regex / format strings
    if val in ['.csv', '.html', '.pdf', '.png', '.jpg', 'UTF-8', 'ISO-8859-1']:
        return True
    # Dates and currency symbols
    if re.match(r'^(₹|\$|€|£|¥|\/|\-|\:|\.|\,|\•|\·|\—|\s)+$', val):
        return True
    if val in ['yyyy-MM-dd', 'dd/MM/yyyy', 'HH:mm', 'dd MMM yyyy', 'dd MMM', 'hh:mm a']:
        return True
    # Codes and prefixes
    if re.match(r'^[A-Z0-9_\-]+(\-[0-9]+|\$\{.*\})?$', val):
        return True
    # Pure status codes like '200', '404'
    if re.match(r'^[0-9]+$', val):
        return True
    return False

findings_by_file = {}

for root, dirs, files in os.walk(adv_dir):
    for fname in sorted(files):
        if not fname.endswith('.dart'):
            continue
        fpath = os.path.join(root, fname).replace('\\', '/')
        with open(fpath, 'r', encoding='utf-8') as f:
            lines = f.readlines()
            
        file_candidates = []
        for line_no, line in enumerate(lines, 1):
            line_str = line.strip()
            if line_str.startswith('//') or line_str.startswith('/*') or line_str.startswith('*'):
                continue
                
            # Find all double or single quoted strings not followed by .tr
            matches = re.finditer(r'''(?<![\w])(?:'([^'\\]*(?:\\.[^'\\]*)*)'|"([^"\\]*(?:\\.[^"\\]*)*)")(?!\s*\.\s*tr)''', line)
            for m in matches:
                val = m.group(1) if m.group(1) is not None else m.group(2)
                val_clean = val.strip()
                if len(val_clean) < 2:
                    continue
                if is_debug_or_internal(line_str, val_clean):
                    continue
                    
                # We are looking for UI text: words, spaces, sentences, labels, snackbars
                # Let's see if this could be displayed to a user
                # e.g., SnackBar title/message, Text widget, fallback text ?? '...', Dialog, etc.
                file_candidates.append((line_no, val_clean, line_str))
                
        if file_candidates:
            findings_by_file[fpath] = file_candidates

print(f"Files with potential user-facing candidates: {len(findings_by_file)}")
for fpath, cands in findings_by_file.items():
    print(f"\n📁 {fpath} ({len(cands)} candidates):")
    for lno, text, snippet in cands:
        print(f"  Line {lno:4d}: \"{text}\"")
        print(f"        Code: {snippet[:110]}")
