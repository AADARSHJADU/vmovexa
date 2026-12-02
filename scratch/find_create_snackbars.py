import re

with open('lib/app/modules/roles/government/create_campaign/controllers/gov_create_campaign_controller.dart', 'r', encoding='utf-8') as f:
    content = f.read()

matches = re.findall(r"Get\.(?:snackbar|rawSnackbar)\(([^)]+)\)", content)
for m in matches:
    lines = [l.strip() for l in m.split('\n') if l.strip()]
    print("GovCreateCampaign Snackbar:", lines[:3])
