import os, re

base_dir = "lib/app/modules/roles/government"

# Regexes
re_snack = re.compile(r'Get\.snackbar\s*\(\s*([^,]+),\s*([^,\)]+)')
re_dialog_title = re.compile(r'title:\s*([^\n,]+)')
re_dialog_content = re.compile(r'content:\s*([^\n,]+)')

for root, _, files in os.walk(base_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        p = os.path.join(root, f)
        with open(p, 'r', encoding='utf-8') as fp:
            lines = fp.readlines()
        for i, line in enumerate(lines):
            l = line.strip()
            if l.startswith('//'):
                continue
            # check Get.snackbar
            m = re_snack.search(line)
            if m:
                arg1 = m.group(1).strip()
                arg2 = m.group(2).strip()
                if (arg1.startswith("'") or arg1.startswith('"')) and '.tr' not in arg1:
                    print(f"{f}:{i+1} [Snackbar arg1] -> {arg1}")
                if (arg2.startswith("'") or arg2.startswith('"')) and '.tr' not in arg2:
                    print(f"{f}:{i+1} [Snackbar arg2] -> {arg2}")

            # check dialog title
            m = re_dialog_title.search(line)
            if m:
                t = m.group(1).strip()
                if (t.startswith("'") or t.startswith('"')) and '.tr' not in t:
                    print(f"{f}:{i+1} [Dialog Title] -> {t}")

            # check dialog content
            m = re_dialog_content.search(line)
            if m:
                t = m.group(1).strip()
                if (t.startswith("'") or t.startswith('"')) and '.tr' not in t:
                    print(f"{f}:{i+1} [Dialog Content] -> {t}")
