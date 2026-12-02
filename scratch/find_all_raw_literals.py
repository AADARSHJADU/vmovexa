import os
import re

adv_dir = 'lib/app/modules/roles/advertiser'

def scan_file(fpath):
    with open(fpath, 'r', encoding='utf-8') as f:
        content = f.read()

    # Remove single line comments and block comments
    # but keep line count accurate by replacing with spaces/newlines
    def repl_block(m):
        return '\n' * m.group(0).count('\n')
    
    cleaned = re.sub(r'/\*.*?\*/', repl_block, content, flags=re.DOTALL)
    
    # We will iterate line by line to keep track of line numbers
    lines = cleaned.split('\n')
    
    raw_strings = []
    
    for line_idx, line in enumerate(lines, 1):
        line_stripped = line.strip()
        if line_stripped.startswith('//'):
            continue
        # ignore import/export
        if line_stripped.startswith('import ') or line_stripped.startswith('export ') or line_stripped.startswith('part '):
            continue
            
        # Find all strings: '...' or "..."
        # Regex for strings not immediately followed by .tr
        # Matches 'string' or "string"
        str_matches = re.finditer(r'''(?<![\w])(?:'([^'\\]*(?:\\.[^'\\]*)*)'|"([^"\\]*(?:\\.[^"\\]*)*)")(?!\s*\.\s*tr)''', line)
        
        for m in str_matches:
            val = m.group(1) if m.group(1) is not None else m.group(2)
            end_pos = m.end()
            
            # Check if immediately followed by .tr (even if space)
            after = line[end_pos:end_pos+10]
            if re.match(r'^\s*\.\s*tr', after):
                continue
                
            val_clean = val.strip()
            # Ignore empty or single char non-letter
            if len(val_clean) < 2:
                continue
            
            # Ignore assets, keys, hex, urls, format strings, symbols
            if re.match(r'^(assets\/|https?:\/\/|\/|[0-9\s\.\,\:\;\-\_\+\*\/\#\@\%\$\(\)\[\]\{\}\<\>\=\!\?\&\|\^\~\`]+$|#[0-9a-fA-F]+$|0x[0-9a-fA-F]+$)', val_clean):
                continue
            # Ignore pure snake_case or kebab-case or camelCase keys (unless containing spaces)
            if ' ' not in val_clean and not any(c.isupper() for c in val_clean):
                # looks like an internal id or key e.g. 'status', 'token', 'campaign_id'
                continue
            # Ignore typical date formats
            if val_clean in ['yyyy-MM-dd', 'dd MMM yyyy', 'dd MMM', 'hh:mm a', 'HH:mm', 'MMM dd, yyyy', 'yyyy-MM-dd HH:mm:ss']:
                continue
            # Ignore mime types / headers
            if val_clean in ['application/json', 'Bearer', 'Authorization', 'Content-Type']:
                continue
                
            raw_strings.append((line_idx, val, line_stripped))
            
    return raw_strings

all_findings = {}

for root, dirs, files in os.walk(adv_dir):
    for fname in sorted(files):
        if not fname.endswith('.dart'):
            continue
        fpath = os.path.join(root, fname).replace('\\', '/')
        findings = scan_file(fpath)
        if findings:
            all_findings[fpath] = findings

print(f"Files with raw string literals: {len(all_findings)}")
for fpath, items in all_findings.items():
    print(f"\n=== {fpath} ({len(items)} items) ===")
    for line_idx, val, snippet in items[:30]:
        print(f"  Line {line_idx}: \"{val}\"")
        print(f"    Snippet: {snippet[:100]}")
    if len(items) > 30:
        print(f"    ... and {len(items)-30} more items")
