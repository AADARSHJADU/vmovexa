with open('lib/app/modules/roles/driver/profile/help_support/view/driver_support_history_view.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()
for i, l in enumerate(lines):
    if any(k in l for k in ['ticket.category', 'ticket.status', 'ticket.priority']):
        print(f"Line {i+1}: {l.strip()}")
