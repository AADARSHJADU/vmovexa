import re

with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    en_keys = set(re.findall(r"'([a-zA-Z0-9_\.]+)':", f.read()))

files = [
    'lib/app/modules/roles/government/billing_invoices/views/gov_billing_invoices_view.dart',
    'lib/app/modules/roles/government/billing_invoices/controllers/gov_billing_invoices_controller.dart',
    'lib/app/modules/roles/government/help_support/views/gov_help_support_view.dart',
    'lib/app/modules/roles/government/help_support/views/gov_raise_ticket_view.dart',
    'lib/app/modules/roles/government/help_support/views/gov_support_history_view.dart',
    'lib/app/modules/roles/government/help_support/controllers/gov_help_support_controller.dart',
    'lib/app/modules/roles/government/help_support/controllers/gov_raise_ticket_controller.dart',
    'lib/app/modules/roles/government/help_support/controllers/gov_support_history_controller.dart',
]

for p in files:
    with open(p, 'r', encoding='utf-8') as f:
        t = f.read()
    keys = re.findall(r'''['"]([a-zA-Z0-9_\.]+)['"]\.tr''', t)
    missing = [k for k in set(keys) if k not in en_keys]
    if missing:
        print(f"File {p} has {len(missing)} missing keys: {missing}")
    else:
        print(f"File {p}: All {len(set(keys))} .tr keys exist in en_us.")
