with open('lib/app/modules/roles/advertiser/dashboard/views/advertiser_dashboard_view.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

line_numbers = [159, 289, 294, 336, 454, 480, 492, 525, 581, 600, 632, 702, 720, 752, 807, 818, 834, 850, 936, 976, 993, 1041, 1058, 1095, 1149, 1165, 1180, 1196, 1217, 1228, 1239, 1477, 1501, 1565, 1574, 1593, 1630, 1648, 1720, 1735, 1795, 1814, 1954, 1967, 1973, 1987, 2022, 2042, 2060, 2116, 2127, 2219, 2287, 2469, 2478, 2546, 2555, 2656, 2665, 2675, 2692, 2757]

for lno in line_numbers:
    snippet = ''.join(lines[lno-1:lno+3]).replace('\n', ' ')
    print(f"{lno:4d}: {snippet[:110]}")
