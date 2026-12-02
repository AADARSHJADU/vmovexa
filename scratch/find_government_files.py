import os

gov_dirs = []
for root, dirs, files in os.walk('lib/app/modules'):
    for d in dirs:
        if 'gov' in d.lower():
            gov_dirs.append(os.path.join(root, d))

print("Government directories found:")
for d in gov_dirs:
    print(d)

# Also check routes or role references
with open('lib/app/routes/app_routes.dart', 'r', encoding='utf-8') as f:
    routes = [l.strip() for l in f if 'gov' in l.lower()]
print("\nGovernment routes in app_routes.dart:")
for r in routes:
    print(r)
