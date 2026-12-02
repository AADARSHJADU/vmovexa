import os
import re

missing_keys = [
    'Cancel', 'Confirm', 'Submit', 'active_campaigns', 'activity.all_categories',
    'analytics', 'analytics_and_reports', 'broadcasts', 'campaigns',
    'common.active', 'common.cancel', 'common.copied', 'common.copy',
    'common.delete', 'common.edit', 'common.live', 'common.notice',
    'common.refresh', 'common.status', 'common.success',
    'could_not_open_pdf_err', 'description_label', 'draft_discarded_msg',
    'draft_restored_success_msg', 'draft_saved_success_msg',
    'driver.trips.verified_telemetry', 'gov_analytics.active',
    'gov_analytics.active_campaigns', 'gov_analytics.active_legend',
    'gov_analytics.averaged_over', 'gov_analytics.completed',
    'gov_analytics.days', 'gov_analytics.emergency_alerts',
    'gov_analytics.emergency_broadcasts', 'gov_analytics.last_month',
    'gov_analytics.n_of_n_active_buses', 'gov_analytics.scheduled',
    'gov_analytics.total', 'gov_analytics.total_campaigns_legend',
    'help_and_legal', 'monitored', 'nav_government', 'pending_scheduled',
    'updating'
]

gov_dir = 'lib/app/modules/roles/government'

usages = {}
for root, dirs, files in os.walk(gov_dir):
    for f in files:
        if f.endswith('.dart'):
            p = os.path.join(root, f)
            with open(p, 'r', encoding='utf-8') as file:
                lines = file.readlines()
            for line_no, line in enumerate(lines, 1):
                for k in missing_keys:
                    if f"'{k}'.tr" in line or f'"{k}".tr' in line or f"'{k}'.trParams" in line:
                        if k not in usages:
                            usages[k] = []
                        usages[k].append((os.path.relpath(p, gov_dir), line_no, line.strip()))

for k in sorted(missing_keys):
    u = usages.get(k, [])
    print(f"Key '{k}': {len(u)} occurrences")
    for file, lno, code in u[:3]:
        print(f"   {file}:{lno} -> {code}")
