two_keys = {
    'en_us': {
        'file_saved': 'File Saved',
        'brand_awareness_obj': 'Brand Awareness',
    },
    'hi_in': {
        'file_saved': 'फ़ाइल सहेजी गई',
        'brand_awareness_obj': 'ब्रांड जागरूकता',
    },
    'bn_in': {
        'file_saved': 'ফাইল সংরক্ষিত হয়েছে',
        'brand_awareness_obj': 'ব্র্যান্ড সচেতনতা',
    },
    'te_in': {
        'file_saved': 'ఫైల్ సేవ్ చేయబడింది',
        'brand_awareness_obj': 'బ్రాండ్ అవగాహన',
    },
    'mr_in': {
        'file_saved': 'फाइल जतन केली',
        'brand_awareness_obj': 'ब्रँड जागरूकता',
    },
    'ta_in': {
        'file_saved': 'கோப்பு சேமிக்கப்பட்டது',
        'brand_awareness_obj': 'பிராண்ட் விழிப்புணர்வு',
    },
    'gu_in': {
        'file_saved': 'ફાઇલ સાચવવામાં આવી',
        'brand_awareness_obj': 'બ્રાન્ડ જાગૃતિ',
    },
    'kn_in': {
        'file_saved': 'ಫೈಲ್ ಉಳಿಸಲಾಗಿದೆ',
        'brand_awareness_obj': 'ಬ್ರ್ಯಾಂಡ್ ಜಾಗೃತಿ',
    },
    'ml_in': {
        'file_saved': 'ഫയൽ സംരക്ഷിച്ചു',
        'brand_awareness_obj': 'ബ്രാൻഡ് അവബോധം',
    },
    'pa_in': {
        'file_saved': 'ਫ਼ਾਈਲ ਸੰਭਾਲੀ ਗਈ',
        'brand_awareness_obj': 'ਬ੍ਰਾਂਡ ਜਾਗਰੂਕਤਾ',
    },
}

for loc, kvs in two_keys.items():
    path = f'lib/app/translations/locales/{loc}.dart'
    with open(path, 'r', encoding='utf-8') as f:
        c = f.read()
    lines_to_add = []
    for k, v in kvs.items():
        if f"'{k}':" not in c:
            v_esc = v.replace("'", "\\'")
            lines_to_add.append(f"  '{k}': '{v_esc}',")
    if lines_to_add:
        insert_str = "\n".join(lines_to_add) + "\n"
        last_brace = c.rfind('};')
        new_c = c[:last_brace] + insert_str + c[last_brace:]
        with open(path, 'w', encoding='utf-8') as f:
            f.write(new_c)
        print(f"Added to {loc}.dart")
print("Done!")
