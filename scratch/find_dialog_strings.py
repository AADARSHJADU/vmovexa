import os, re

base_dir = "lib/app/modules/roles/government"

re_dialog = re.compile(r'(?:AlertDialog|Get\.defaultDialog|Get\.dialog)\s*\((.*?)\)\s*;', re.DOTALL)

for root, _, files in os.walk(base_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        p = os.path.join(root, f)
        with open(p, 'r', encoding='utf-8') as fp:
            content = fp.read()

        for m in re_dialog.finditer(content):
            snippet = m.group(1)
            line_no = content[:m.start()].count('\n') + 1
            # find raw strings in snippet
            for s in re.finditer(r'[\'\"]([A-Z][a-zA-Z0-9\s,\.!\?\-]{3,})[\'\"]', snippet):
                raw = s.group(1)
                end = s.end()
                rest = snippet[end:end+10]
                if '.tr' not in rest and not raw.startswith('Color') and not raw.startswith('0x'):
                    print(f"{f}:{line_no} [Dialog Raw String] -> {raw}")
