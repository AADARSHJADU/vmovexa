import os
import re

gov_dir = 'lib/app/modules/roles/government'

def is_suspicious(s):
    s = s.strip()
    if len(s) < 3:
        return False
    # Exclude technical strings, routes, assets, URLs, hex, regex, file extensions
    if s.startswith('/') or s.startswith('assets/') or s.startswith('http://') or s.startswith('https://'):
        return False
    if s.startswith('#') or s.startswith('0x'):
        return False
    if re.match(r'^[a-z0-9_.]+$', s): # snake_case key or technical id
        return False
    if re.match(r'^[A-Z0-9_]+$', s): # CONSTANT_CASE
        return False
    if re.match(r'^[\d\s₹$€£%.,/\\:\-_+#@!?*()[\]{}|<>~`\'"=&]+$', s):
        return False
    if re.match(r'^[0-9]+(?:\.[0-9]+)?(?:[a-zA-Z%]+)?$', s):
        return False
    # Check if string has at least 3 alphabetical chars and word-like structure
    if re.search(r'[a-zA-Z]{3,}', s):
        # exclude common technical values: 'center', 'start', 'end', 'video', 'image', 'audio', 'charge', 'discount', 'tax', 'monospace'
        tech_words = {'center', 'start', 'end', 'video', 'image', 'audio', 'charge', 'discount', 'tax', 'monospace', 'bold', 'normal', 'circular', 'horizontal', 'vertical', 'contain', 'cover', 'stretch', 'fill', 'none', 'auto', 'light', 'dark', 'all', 'partial', 'pending', 'approved', 'revoked', 'expired', 'active', 'inactive', 'draft', 'submitted', 'rejected', 'in_progress', 'open', 'resolved', 'closed', 'high', 'medium', 'low', 'urgent', 'critical', 'true', 'false', 'null'}
        if s.lower() in tech_words:
            return False
        return True
    return False

print("=== DEEP SCAN FOR ANY UNTRANSLATED STRING LITERALS IN GOVERNMENT FLOW ===")
findings = []

for root, _, files in os.walk(gov_dir):
    for f in files:
        if f.endswith('.dart'):
            path = os.path.join(root, f).replace('\\', '/')
            with open(path, 'r', encoding='utf-8') as fp:
                lines = fp.readlines()
            for line_no, line in enumerate(lines, 1):
                clean_line = line.strip()
                if clean_line.startswith('//') or clean_line.startswith('/*') or clean_line.startswith('*'):
                    continue
                # Extract single or double quoted string literals
                # Regex for string literals: '...' or "..."
                strings = re.findall(r"(?<![\w])['\"]([^'\"\n]{3,})['\"](?!\w)", clean_line)
                for s in strings:
                    if is_suspicious(s):
                        # Check if .tr is called on it: 'string'.tr or "string".tr
                        if f"'{s}'.tr" not in clean_line and f'"{s}".tr' not in clean_line:
                            # Also check if it's a key in a map or model
                            # e.g. key: 'val'
                            findings.append((os.path.basename(path), line_no, s, clean_line))

# Group findings by file
file_groups = {}
for fname, lno, s, ltext in findings:
    if fname not in file_groups:
        file_groups[fname] = []
    file_groups[fname].append((lno, s, ltext))

for fname, items in file_groups.items():
    print(f"\n--- {fname} ({len(items)} items) ---")
    for lno, s, ltext in items[:15]: # show up to 15 per file
        print(f"  Line {lno}: '{s}' -> {ltext[:80]}")
    if len(items) > 15:
        print(f"  ... and {len(items) - 15} more")

