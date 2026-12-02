with open('lib/app/modules/roles/government/billing_invoices/views/gov_billing_invoices_view.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i, l in enumerate(lines):
    if 'status' in l.lower():
        print(f"{i+1}: {l.strip()}")
