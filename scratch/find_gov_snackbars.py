import re

with open('lib/app/modules/roles/government/dashboard/controllers/government_dashboard_controller.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# find Get.snackbar or similar
matches = re.findall(r"Get\.(?:snackbar|rawSnackbar)\(\s*['\"]([^'\"]+)['\"]\s*,\s*['\"]([^'\"]+)['\"]", content)
for m in matches:
    print("Snackbar:", m)

# also check Snackbars with variables
matches2 = re.findall(r"Get\.(?:snackbar|rawSnackbar)\(([^)]+)\)", content)
for m in matches2:
    lines = [l.strip() for l in m.split('\n') if l.strip()]
    print("Call:", lines[:2])
