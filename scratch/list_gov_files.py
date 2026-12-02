import os

files_list = []
for root, dirs, files in os.walk('lib/app/modules/roles/government'):
    for f in files:
        if f.endswith('.dart'):
            files_list.append(os.path.join(root, f))

print(f"Total dart files in government: {len(files_list)}")
for f in sorted(files_list):
    print(f)
