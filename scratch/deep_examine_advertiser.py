import os
import re

adv_dir = 'lib/app/modules/roles/advertiser'

# Patterns to ignore
IGNORE_PATTERNS = [
    r'^[0-9\s\.\,\:\;\-\_\+\*\/\#\@\%\$\(\)\[\]\{\}\<\>\=\!\?\&\|\^\~\`\'\"]+$', # Pure symbols/numbers
    r'^#[0-9a-fA-F]{3,8}$', # Colors
    r'^0x[0-9a-fA-F]+$', # Hex
    r'^assets\/.*', # Assets
    r'^\/.*', # Paths
    r'^[a-z0-9_\-]+$', # Identifiers/keys
    r'^(GET|POST|PUT|DELETE|PATCH)$',
    r'^(true|false|null)$',
    r'^https?:\/\/.*',
    r'^[A-Z0-9_-]+$', # Constants / Enums
    r'^dd\s+[MMM|MM|yyyy].*',
    r'^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+$', # Emails
    r'^\+?[0-9\s-]{7,}$', # Phone numbers
    r'^(en|hi|bn|te|mr|ta|gu|kn|ml|pa)$', # Language codes
]

def should_ignore(s):
    s = s.strip()
    if not s:
        return True
    for pat in IGNORE_PATTERNS:
        if re.match(pat, s):
            return True
    return False

# Patterns to detect UI strings
ui_patterns = [
    (r"Text\(\s*'([^'\\]*(?:\\.[^'\\]*)*)'(?!\s*\.\s*tr)", "Text('...') without .tr"),
    (r'Text\(\s*"([^"\\]*(?:\\.[^"\\]*)*)"(?!\s*\.\s*tr)', 'Text("...") without .tr'),
    (r"TextSpan\(\s*text:\s*'([^'\\]*(?:\\.[^'\\]*)*)'(?!\s*\.\s*tr)", "TextSpan('...') without .tr"),
    (r'TextSpan\(\s*text:\s*"([^"\\]*(?:\\.[^"\\]*)*)"(?!\s*\.\s*tr)', 'TextSpan("...") without .tr'),
    (r"hintText:\s*'([^'\\]*(?:\\.[^'\\]*)*)'(?!\s*\.\s*tr)", "hintText without .tr"),
    (r'hintText:\s*"([^"\\]*(?:\\.[^"\\]*)*)"(?!\s*\.\s*tr)', 'hintText without .tr'),
    (r"labelText:\s*'([^'\\]*(?:\\.[^'\\]*)*)'(?!\s*\.\s*tr)", "labelText without .tr"),
    (r'labelText:\s*"([^"\\]*(?:\\.[^"\\]*)*)"(?!\s*\.\s*tr)', 'labelText without .tr'),
    (r"tooltip:\s*'([^'\\]*(?:\\.[^'\\]*)*)'(?!\s*\.\s*tr)", "tooltip without .tr"),
    (r'tooltip:\s*"([^"\\]*(?:\\.[^"\\]*)*)"(?!\s*\.\s*tr)', 'tooltip without .tr'),
    (r"Get\.snackbar\(\s*'([^'\\]*(?:\\.[^'\\]*)*)'(?!\s*\.\s*tr)", "Get.snackbar title without .tr"),
    (r'Get\.snackbar\(\s*"([^"\\]*(?:\\.[^"\\]*)*)"(?!\s*\.\s*tr)', 'Get.snackbar title without .tr'),
    (r"Get\.snackbar\([^,]+,\s*'([^'\\]*(?:\\.[^'\\]*)*)'(?!\s*\.\s*tr)", "Get.snackbar message without .tr"),
    (r'Get\.snackbar\([^,]+,\s*"([^"\\]*(?:\\.[^"\\]*)*)"(?!\s*\.\s*tr)', 'Get.snackbar message without .tr'),
]

results = []

for root, dirs, files in os.walk(adv_dir):
    for fname in sorted(files):
        if not fname.endswith('.dart'):
            continue
        fpath = os.path.join(root, fname).replace('\\', '/')
        with open(fpath, 'r', encoding='utf-8') as f:
            lines = f.readlines()
        
        for line_no, line in enumerate(lines, 1):
            line_str = line.strip()
            if line_str.startswith('//') or line_str.startswith('/*') or line_str.startswith('*'):
                continue
            
            for pat, desc in ui_patterns:
                matches = re.findall(pat, line)
                for m in matches:
                    if not should_ignore(m):
                        # Filter out things that are already translated or variable expressions
                        if not m.startswith('$') and not m.endswith('.tr'):
                            results.append({
                                'file': fpath,
                                'line': line_no,
                                'desc': desc,
                                'text': m,
                                'snippet': line_str[:120]
                            })

print(f"Total potential static UI candidates: {len(results)}")
for r in results:
    print(f"[{r['file']}:{r['line']}] ({r['desc']}) -> \"{r['text']}\"")
    print(f"   Line: {r['snippet']}")
