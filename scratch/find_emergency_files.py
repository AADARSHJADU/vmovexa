import os

for root, dirs, files in os.walk('lib/app/modules/roles/government'):
    for f in files:
        if 'emergency' in f.lower():
            print(os.path.join(root, f))
