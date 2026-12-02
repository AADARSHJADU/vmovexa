with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()

test_keys = [
    'campaign_name_hint',
    'campaign_desc_hint',
    'search_route_bus_hint',
    'hide_screens',
    'view_screens',
    'common_on',
    'common_off',
    'start_time_label',
    'end_time_label',
    'paid_status',
    'sanction_status',
    'status_in_progress',
    'status_passed',
    'status_pending',
    'status_settled',
    'status_active',
    'status_finished',
    'status_waiting_launch',
    'status_future',
    'scope_network',
    'scope_routes',
    'filter_query_label',
    'filter_severity_label',
    'filter_tab_label',
    'objective_brand_awareness',
    'objective_drive_sales',
    'cat_retail',
    'cat_healthcare',
    'cat_education'
]

for k in test_keys:
    if f"'{k}'" in text or f'"{k}"' in text:
        print(f"EXISTS: {k}")
    else:
        print(f"MISSING: {k}")
