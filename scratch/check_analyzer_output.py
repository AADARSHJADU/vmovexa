with open(r'C:/Users/akash it/.gemini/antigravity/brain/42fb9b0a-c162-431f-868f-ae675820448b/.system_generated/steps/33153/output.txt', 'r', encoding='utf-8') as f:
    lines = f.readlines()

errors = [l for l in lines if ' error - ' in l]
warnings = [l for l in lines if ' warning - ' in l]
infos = [l for l in lines if ' info - ' in l]

print(f"Total Errors: {len(errors)}")
for e in errors:
    print(e.strip())

print(f"Total Warnings: {len(warnings)}")
for w in warnings:
    print(w.strip())

print(f"Total Infos (deprecations): {len(infos)}")
