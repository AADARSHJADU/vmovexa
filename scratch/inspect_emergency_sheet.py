with open('lib/app/modules/roles/government/dashboard/views/gov_emergency_details_sheet.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for line_no in [101, 114, 164, 189, 215, 237, 347, 381, 406, 434, 451, 482, 501, 518, 535, 551]:
    start = max(0, line_no - 2)
    end = min(len(lines), line_no + 3)
    print(f"--- Around Line {line_no} ---")
    print(''.join(lines[start:end]))
