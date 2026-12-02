import os

for root, dirs, files in os.walk('lib/app/modules/roles/driver/profile/help_support'):
    for f in files:
        path = os.path.join(root, f)
        with open(path, 'r', encoding='utf-8') as file:
            text = file.read()
            if 'category' in text.lower():
                print(f"=== {path} ===")
                for line in text.split('\n'):
                    if any(k in line for k in ['categories', 'category', 'Category']):
                        print("  ", line.strip())
