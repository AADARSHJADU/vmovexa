import os
import re

adv_dir = 'lib/app/modules/roles/advertiser'

def check_multiline_patterns(fpath, content):
    results = []
    
    # 1. Multi-line Get.snackbar( title, message )
    for m in re.finditer(r'Get\.snackbar\s*\((.*?)\);', content, re.DOTALL):
        snippet = m.group(1)
        start_pos = m.start()
        line_no = content[:start_pos].count('\n') + 1
        
        # Extract string literals in snackbar arguments
        args = re.findall(r'''(['"])(.*?)\1''', snippet)
        for quote, str_val in args:
            str_val_clean = str_val.strip()
            # check if followed by .tr in snippet
            # look for 'str_val' or "str_val" followed by .tr
            pat = re.escape(quote + str_val + quote) + r'\s*\.\s*tr'
            if not re.search(pat, snippet):
                # not followed by .tr
                if any(c.isalpha() for c in str_val_clean) and ' ' in str_val_clean:
                    results.append((line_no, "Get.snackbar raw string", str_val_clean, snippet[:100].replace('\n', ' ')))

    # 2. Multi-line Text( '...' )
    for m in re.finditer(r'''\bText\s*\(\s*(?:const\s+)?(['"])(.*?)\1\s*(?=[,\)])''', content, re.DOTALL):
        quote, str_val = m.group(1), m.group(2)
        start_pos = m.start()
        line_no = content[:start_pos].count('\n') + 1
        
        # Check if .tr is attached
        match_end = m.end()
        after = content[match_end:match_end+15]
        if not re.match(r'^\s*\.\s*tr', after):
            val_clean = str_val.strip()
            if any(c.isalpha() for c in val_clean) and not re.match(r'^(http|\/|[0-9\s\.\,\:\;\-\_\+\*\/\#\@\%\$\(\)\[\]\{\}\<\>\=\!\?\&\|\^\~\`]+$)', val_clean):
                if val_clean not in ['monospace', 'NA', 'N/A']:
                    results.append((line_no, "Text widget raw string", val_clean, content[start_pos:start_pos+80].replace('\n', ' ')))

    # 3. Multi-line TextSpan( text: '...' )
    for m in re.finditer(r'''\bTextSpan\s*\([^)]*?\btext\s*:\s*(['"])(.*?)\1''', content, re.DOTALL):
        quote, str_val = m.group(1), m.group(2)
        start_pos = m.start()
        line_no = content[:start_pos].count('\n') + 1
        
        match_end = m.end()
        after = content[match_end:match_end+15]
        if not re.match(r'^\s*\.\s*tr', after):
            val_clean = str_val.strip()
            if any(c.isalpha() for c in val_clean):
                results.append((line_no, "TextSpan raw string", val_clean, content[start_pos:start_pos+80].replace('\n', ' ')))

    # 4. Multi-line AlertDialog / Dialog titles or contents
    # e.g. title: Text('...'), content: Text('...')
    for m in re.finditer(r'''\b(title|content)\s*:\s*Text\s*\(\s*(?:const\s+)?(['"])(.*?)\2''', content, re.DOTALL):
        field, quote, str_val = m.group(1), m.group(2), m.group(3)
        start_pos = m.start()
        line_no = content[:start_pos].count('\n') + 1
        match_end = m.end()
        after = content[match_end:match_end+15]
        if not re.match(r'^\s*\.\s*tr', after):
            val_clean = str_val.strip()
            if any(c.isalpha() for c in val_clean):
                results.append((line_no, f"Dialog {field} raw string", val_clean, content[start_pos:start_pos+80].replace('\n', ' ')))

    # 5. DropdownMenuItem child: Text('...') or value: '...'
    for m in re.finditer(r'''DropdownMenuItem\s*<[^>]+>\s*\([^)]*?child\s*:\s*Text\s*\(\s*(?:const\s+)?(['"])(.*?)\1''', content, re.DOTALL):
        quote, str_val = m.group(1), m.group(2)
        start_pos = m.start()
        line_no = content[:start_pos].count('\n') + 1
        match_end = m.end()
        after = content[match_end:match_end+15]
        if not re.match(r'^\s*\.\s*tr', after):
            val_clean = str_val.strip()
            if any(c.isalpha() for c in val_clean):
                results.append((line_no, "DropdownMenuItem child Text raw string", val_clean, content[start_pos:start_pos+80].replace('\n', ' ')))

    return results

all_results = {}
for root, dirs, files in os.walk(adv_dir):
    for fname in sorted(files):
        if not fname.endswith('.dart'):
            continue
        fpath = os.path.join(root, fname).replace('\\', '/')
        with open(fpath, 'r', encoding='utf-8') as f:
            c = f.read()
        res = check_multiline_patterns(fpath, c)
        if res:
            all_results[fpath] = res

print(f"Total files with multiline UI findings: {len(all_results)}")
for fpath, items in all_results.items():
    print(f"\n📁 {fpath} ({len(items)} findings):")
    for lno, kind, val, snippet in items:
        print(f"  Line {lno}: [{kind}] \"{val}\"")
        print(f"       Code: {snippet}")
