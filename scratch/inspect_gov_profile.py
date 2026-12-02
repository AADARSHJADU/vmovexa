with open('lib/app/modules/roles/government/goverment_profile/controller/goverment_profile_controller.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i, l in enumerate(lines, 1):
    s = l.strip()
    if any(k in s for k in ['Get.snackbar', 'Get.bottomSheet', 'Get.dialog', 'AlertDialog', 'Text(']):
        print(f"Line {i}: {s}")
