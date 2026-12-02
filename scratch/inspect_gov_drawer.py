with open('lib/app/modules/roles/government/dashboard/widgets/gov_side_drawer.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for line_no in [68, 127, 139, 149, 352, 374, 415, 431, 449, 462]:
    start = max(0, line_no - 2)
    end = min(len(lines), line_no + 3)
    print(f"--- Around Line {line_no} ---")
    print(''.join(lines[start:end]))
