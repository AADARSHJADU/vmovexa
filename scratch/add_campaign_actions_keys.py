# scratch/add_campaign_actions_keys.py

extra_translations = {
    'campaign_updated_success': {
        'en_us': 'Campaign updated successfully',
        'hi_in': 'अभियान सफलतापूर्वक अपडेट किया गया',
        'bn_in': 'ক্যাম্পেইন সফলভাবে আপডেট করা হয়েছে',
        'te_in': 'ప్రచారం విజయవంతంగా నవీకరించబడింది',
        'mr_in': 'मोहीम यशस्वीरित्या अपडेट केली',
        'ta_in': 'பிரச்சாரம் வெற்றிகரமாக புதுப்பிக்கப்பட்டது',
        'gu_in': 'ઝુંબેશ સફળતાપૂર્વક અપડેટ થઈ',
        'kn_in': 'ಅಭಿಯಾನ ಯಶಸ್ವಿಯಾಗಿ ನವೀಕರಿಸಲಾಗಿದೆ',
        'ml_in': 'ക്യാമ്പയിൻ വിജയകരമായി അപ്‌ഡേറ്റുചെയ്‌തു',
        'pa_in': 'ਮੁਹਿੰਮ ਸਫਲਤਾਪੂਰਵਕ ਅੱਪਡੇਟ ਕੀਤੀ ਗਈ',
    },
    'campaign_update_failed': {
        'en_us': 'Failed to update campaign',
        'hi_in': 'अभियान अपडेट करने में विफल',
        'bn_in': 'ক্যাম্পেইন আপডেট করতে ব্যর্থ হয়েছে',
        'te_in': 'ప్రచారాన్ని నవీకరించడం విఫలమైంది',
        'mr_in': 'मोहीम अपडेट करण्यात अयशस्वी',
        'ta_in': 'பிரச்சாரத்தைப் புதுப்பிக்க முடியவில்லை',
        'gu_in': 'ઝુંબેશ અપડેટ કરવામાં નિષ્ફળ',
        'kn_in': 'ಅಭಿಯಾನವನ್ನು ನವೀಕರಿಸಲು ವಿಫಲವಾಗಿದೆ',
        'ml_in': 'ക്യാമ്പയിൻ അപ്ഡേറ്റ് ചെയ്യുന്നതിൽ പരാജയപ്പെട്ടു',
        'pa_in': 'ਮੁਹਿੰਮ ਅੱਪਡੇਟ ਕਰਨ ਵਿੱਚ ਅਸਫਲ',
    },
    'campaign_create_failed': {
        'en_us': 'Failed to create campaign',
        'hi_in': 'अभियान बनाने में विफल',
        'bn_in': 'ক্যাম্পেইন তৈরি করতে ব্যর্থ হয়েছে',
        'te_in': 'ప్రచారాన్ని సృష్టించడం విఫలమైంది',
        'mr_in': 'मोहीम तयार करण्यात अयशस्वी',
        'ta_in': 'பிரச்சாரத்தை உருவாக்க முடியவில்லை',
        'gu_in': 'ઝુંબેશ બનાવવામાં નિષ્ફળ',
        'kn_in': 'ಅಭಿಯಾನವನ್ನು ರಚಿಸಲು ವಿಫಲವಾಗಿದೆ',
        'ml_in': 'ക്യാമ്പയിൻ സൃഷ്‌ടിക്കുന്നതിൽ പരാജയപ്പെട്ടു',
        'pa_in': 'ਮੁਹਿੰਮ ਬਣਾਉਣ ਵਿੱਚ ਅਸਫਲ',
    },
}

locales = ['en_us', 'hi_in', 'bn_in', 'te_in', 'mr_in', 'ta_in', 'gu_in', 'kn_in', 'ml_in', 'pa_in']

for loc in locales:
    file_path = f'lib/app/translations/locales/{loc}.dart'
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    last_brace_idx = content.rfind('};')
    if last_brace_idx == -1:
        print(f"ERROR in {file_path}")
        continue

    lines = []
    for k, trans in extra_translations.items():
        v = trans[loc].replace("'", "\\'")
        lines.append(f"  '{k}': '{v}',")

    injection = "\n" + "\n".join(lines) + "\n"
    new_content = content[:last_brace_idx] + injection + content[last_brace_idx:]

    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(new_content)
    print(f"Injected extra keys into {file_path}")
