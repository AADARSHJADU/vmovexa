with open('lib/app/modules/roles/government/dashboard/controllers/government_dashboard_controller.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

import re
for i, l in enumerate(lines, 1):
    if any(k in l for k in ['Get.snackbar', 'Get.defaultDialog', 'showCustomSnackbar', 'AlertDialog']):
        print(f"Line {i}: {l.strip()}")
        # print next few lines
        for j in range(i, min(len(lines), i+8)):
            print(f"   {lines[j].strip()}")
