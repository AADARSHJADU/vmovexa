import os, re

base_dir = "lib/app/modules/roles/government"

# Match Get.snackbar across multiple lines
re_snack_multiline = re.compile(r'Get\.snackbar\s*\(\s*([^,]+?)\s*,\s*([^,]+?)(?:,|\))', re.DOTALL)

for root, _, files in os.walk(base_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        p = os.path.join(root, f)
        with open(p, 'r', encoding='utf-8') as fp:
            content = fp.read()

        for m in re_snack_multiline.finditer(content):
            arg1 = m.group(1).strip()
            arg2 = m.group(2).strip()
            # calculate line number
            line_no = content[:m.start()].count('\n') + 1

            if (arg1.startswith("'") or arg1.startswith('"')) and '.tr' not in arg1:
                print(f"{f}:{line_no} [Snackbar Arg1] -> {arg1}")
            if (arg2.startswith("'") or arg2.startswith('"')) and '.tr' not in arg2:
                print(f"{f}:{line_no} [Snackbar Arg2] -> {arg2}")
