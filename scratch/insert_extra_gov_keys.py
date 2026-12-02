import os

locales_extra = {
    'en_us': {
        'item_hardware_rental': 'Hardware Maintenance & IoT Rental',
        'item_creative_design': 'Creative Verification & Compliance',
        'item_onboarding_setup': 'Deployment & Fleet Onboarding',
        'item_discount_volume': 'High Frequency Broadcast Discount',
        'item_discount_promo': 'Welfare Campaign Concession',
        'item_custom_fee': 'Custom Surcharge / Fee',
        'daily_transit_window_desc': 'Select the daily transit broadcast window during which onboard screens actively loop your ad.',
        'slot_prime_transit': 'Prime Transit',
        'slot_full_day': 'Full Day',
        'slot_morning_rush': 'Morning Rush',
        'slot_evening_rush': 'Evening Rush',
        'badge_best': 'Best',
    },
    'hi_in': {
        'item_hardware_rental': 'हार्डवेयर रखरखाव और IoT किराया',
        'item_creative_design': 'क्रिएटिव सत्यापन और अनुपालन',
        'item_onboarding_setup': 'तैनाती और फ्लीट ऑनबोर्डिंग',
        'item_discount_volume': 'उच्च आवृत्ति प्रसारण छूट',
        'item_discount_promo': 'कल्याणकारी अभियान रियायत',
        'item_custom_fee': 'कस्टम अधिभार / शुल्क',
        'daily_transit_window_desc': 'दैनिक ट्रांजिट प्रसारण विंडो चुनें जिसके दौरान स्क्रीन सक्रिय रूप से विज्ञापन दिखाएंगी।',
        'slot_prime_transit': 'प्राइम ट्रांजिट',
        'slot_full_day': 'पूरा दिन',
        'slot_morning_rush': 'सुबह का समय (रश)',
        'slot_evening_rush': 'शाम का समय (रश)',
        'badge_best': 'सर्वोत्तम',
    },
    'bn_in': {
        'item_hardware_rental': 'হার্ডওয়্যার রক্ষণাবেক্ষণ ও IoT ভাড়া',
        'item_creative_design': 'ক্রিয়েটিভ যাচাইকরণ ও সম্মতি',
        'item_onboarding_setup': 'মোতায়েন ও ফ্লিট অনবোর্ডিং',
        'item_discount_volume': 'উচ্চ ফ্রিকোয়েন্সি সম্প্রচার ছাড়',
        'item_discount_promo': 'কল্যাণমূলক প্রচার ছাড়',
        'item_custom_fee': 'কাস্টম সারচার্জ / ফি',
        'daily_transit_window_desc': 'দৈনিক ট্রানজিট সম্প্রচার উইন্ডো নির্বাচন করুন যার মধ্যে স্ক্রিনগুলি সক্রিয় থাকবে।',
        'slot_prime_transit': 'প্রাইম ট্রানজিট',
        'slot_full_day': 'সারা দিন',
        'slot_morning_rush': 'সকালের ভিড়',
        'slot_evening_rush': 'সন্ধ্যার ভিড়',
        'badge_best': 'সেরা',
    },
    'te_in': {
        'item_hardware_rental': 'హార్డ్‌వేర్ నిర్వహణ & IoT అద్దె',
        'item_creative_design': 'సృజనాత్మక ధృవీకరణ & సమ్మతి',
        'item_onboarding_setup': 'ఫ్లీట్ విస్తరణ & ఆన్‌బోర్డింగ్',
        'item_discount_volume': 'అధిక ఫ్రీక్వెన్సీ ప్రసార తగ్గింపు',
        'item_discount_promo': 'సంక్షేమ ప్రచార రాయితీ',
        'item_custom_fee': 'కస్టమ్ సర్‌ఛార్జ్ / రుసుము',
        'daily_transit_window_desc': 'ఆన్‌బోర్డ్ స్క్రీన్‌లు యాక్టివ్‌గా ఉండే రోజువారీ ప్రసార సమయాన్ని ఎంచుకోండి.',
        'slot_prime_transit': 'ప్రైమ్ ట్రాన్సిట్',
        'slot_full_day': 'పూర్తి రోజు',
        'slot_morning_rush': 'ఉదయం రద్దీ',
        'slot_evening_rush': 'సాయంత్రం రద్దీ',
        'badge_best': 'ఉత్తమ',
    },
    'mr_in': {
        'item_hardware_rental': 'हार्डवेअर देखभाल आणि IoT भाडे',
        'item_creative_design': 'क्रिएटिव्ह पडताळणी आणि अनुपालन',
        'item_onboarding_setup': 'तैनातीत फ्लीट ऑनबोर्डिंग',
        'item_discount_volume': 'उच्च वारंवारता प्रसारण सवलत',
        'item_discount_promo': 'कल्याणकारी मोहीम सवलत',
        'item_custom_fee': 'कस्टम अधिभार / शुल्क',
        'daily_transit_window_desc': 'दैनिक ट्रान्झिट प्रसारण वेळ निवडा ज्या दरम्यान ऑनबोर्ड स्क्रीन सक्रिय राहतील.',
        'slot_prime_transit': 'प्राइम ट्रान्झिट',
        'slot_full_day': 'पूर्ण दिवस',
        'slot_morning_rush': 'सकाळची गर्दी',
        'slot_evening_rush': 'संध्याकाळची गर्दी',
        'badge_best': 'सर्वोत्तम',
    },
    'ta_in': {
        'item_hardware_rental': 'வன்பொருள் பராமரிப்பு & IoT வாடகை',
        'item_creative_design': 'சரிபார்ப்பு & இணக்கம்',
        'item_onboarding_setup': 'வரிசைப்படுத்தல் & இணைப்பு',
        'item_discount_volume': 'அதிக அதிர்வெண் ஒளிபரப்பு தள்ளுபடி',
        'item_discount_promo': 'மக்கள் நல பிரச்சார சலுகை',
        'item_custom_fee': 'தனிப்பயன் கூடுதல் கட்டணம்',
        'daily_transit_window_desc': 'திரைகள் விளம்பரத்தை இயக்கும் தினசரி ஒளிபரப்பு சாளரத்தைத் தேர்ந்தெடுக்கவும்.',
        'slot_prime_transit': 'பிரைம் ட்ரான்ஸிட்',
        'slot_full_day': 'முழு நாள்',
        'slot_morning_rush': 'காலை நெரிசல்',
        'slot_evening_rush': 'மாலை நெரிசல்',
        'badge_best': 'சிறந்தது',
    },
    'gu_in': {
        'item_hardware_rental': 'હાર્ડવેર જાળવણી અને IoT ભાડું',
        'item_creative_design': 'ક્રિએટિવ ચકાસણી અને પાલન',
        'item_onboarding_setup': 'કાફલો ઓનબોર્ડિંગ',
        'item_discount_volume': 'ઉચ્ચ આવર્તન પ્રસારણ ડિસ્કાઉન્ટ',
        'item_discount_promo': 'કલ્યાણ ઝુંબેશ છૂટછાટ',
        'item_custom_fee': 'કસ્ટમ સરચાર્જ / ફી',
        'daily_transit_window_desc': 'દૈનિક ટ્રાન્ઝિટ પ્રસારણ સમય પસંદ કરો જેમાં સ્ક્રીન સક્રિય રહે.',
        'slot_prime_transit': 'પ્રાઇમ ટ્રાન્ઝિટ',
        'slot_full_day': 'આખો દિવસ',
        'slot_morning_rush': 'સવારનો ધસારો',
        'slot_evening_rush': 'સાંજનો ધસારો',
        'badge_best': 'શ્રેષ્ઠ',
    },
    'kn_in': {
        'item_hardware_rental': 'ಹಾರ್ಡ್‌ವೇರ್ ನಿರ್ವಹಣೆ & IoT ಬಾಡಿಗೆ',
        'item_creative_design': 'ಕ್ರಿಯೇಟಿವ್ ಪರಿಶೀಲನೆ & ಅನುಸರಣೆ',
        'item_onboarding_setup': 'ಫ್ಲೀಟ್ ನಿಯೋಜನೆ & ಆನ್‌ಬೋರ್ಡಿಂಗ್',
        'item_discount_volume': 'ಹೆಚ್ಚಿನ ಆವರ್ತನ ಪ್ರಸಾರ ರಿಯಾಯಿತಿ',
        'item_discount_promo': 'ಕಲ್ಯಾಣ ಅಭಿಯಾನ ರಿಯಾಯಿತಿ',
        'item_custom_fee': 'ಕಸ್ಟಮ್ ಹೆಚ್ಚುವರಿ ಶುಲ್ಕ',
        'daily_transit_window_desc': 'ಪರದೆಗಳು ಜಾಹೀರಾತನ್ನು ಪ್ರಸಾರ ಮಾಡುವ ದೈನಂದಿನ ಸಮಯವನ್ನು ಆಯ್ಕೆಮಾಡಿ.',
        'slot_prime_transit': 'ಪ್ರೈಮ್ ಟ್ರಾನ್ಸಿಟ್',
        'slot_full_day': 'ಪೂರ್ಣ ದಿನ',
        'slot_morning_rush': 'ಬೆಳಗಿನ ರಶ್',
        'slot_evening_rush': 'ಸಂಜೆಯ ರಶ್',
        'badge_best': 'ಉತ್ತಮ',
    },
    'ml_in': {
        'item_hardware_rental': 'ഹാർഡ്‌വെയർ പരിപാലനം & IoT വാടക',
        'item_creative_design': 'ക്രിയേറ്റീവ് സ്ഥിരീകരണം & പാലിക്കൽ',
        'item_onboarding_setup': 'ഫ്ലീറ്റ് ഓൺബോർഡിംഗ്',
        'item_discount_volume': 'ഉയർന്ന ആവൃത്തി പ്രക്ഷേപണ കിഴിവ്',
        'item_discount_promo': 'ക്ഷേമ കാമ്പെയ്ൻ ഇളവ്',
        'item_custom_fee': 'ഇഷ്‌ടാനുസൃത സർചാർജ് / ഫീസ്',
        'daily_transit_window_desc': 'സ്‌ക്രീനുകൾ സജീവമാകുന്ന പ്രതിദിന പ്രക്ഷേപണ സമയം തിരഞ്ഞെടുക്കുക.',
        'slot_prime_transit': 'പ്രൈം ട്രാൻസിറ്റ്',
        'slot_full_day': 'പൂർണ്ണ ദിവസം',
        'slot_morning_rush': 'രാവിലത്തെ തിരക്ക്',
        'slot_evening_rush': 'വൈകുന്നേരത്തെ തിരക്ക്',
        'badge_best': 'ഏറ്റവും മികച്ചത്',
    },
    'pa_in': {
        'item_hardware_rental': 'ਹਾਰਡਵੇਅਰ ਰੱਖ-ਰਖਾਅ ਅਤੇ IoT ਕਿਰਾਇਆ',
        'item_creative_design': 'ਕ੍ਰਿਏਟਿਵ ਪੁਸ਼ਟੀਕਰਨ ਅਤੇ ਪਾਲਣਾ',
        'item_onboarding_setup': 'ਫਲੀਟ ਆਨਬੋਰਡਿੰਗ',
        'item_discount_volume': 'ਉੱਚ ਆਵਿਰਤੀ ਪ੍ਰਸਾਰਣ ਛੋਟ',
        'item_discount_promo': 'ਭਲਾਈ ਮੁਹਿੰਮ ਰਿਆਇਤ',
        'item_custom_fee': 'ਕਸਟਮ ਸਰਚਾਰਜ / ਫੀਸ',
        'daily_transit_window_desc': 'ਰੋਜ਼ਾਨਾ ਪ੍ਰਸਾਰਣ ਸਮਾਂ ਚੁਣੋ ਜਿਸ ਦੌਰਾਨ ਸਕ੍ਰੀਨਾਂ ਸਰਗਰਮ ਰਹਿਣਗੀਆਂ।',
        'slot_prime_transit': 'ਪ੍ਰਾਈਮ ਟਰਾਂਜ਼ਿਟ',
        'slot_full_day': 'ਪੂਰਾ ਦਿਨ',
        'slot_morning_rush': 'ਸਵੇਰ ਦਾ ਰਸ਼',
        'slot_evening_rush': 'ਸ਼ਾਮ ਦਾ ਰਸ਼',
        'badge_best': 'ਸਰਵੋਤਮ',
    },
}

for lang, kvs in locales_extra.items():
    file_path = f'lib/app/translations/locales/{lang}.dart'
    if not os.path.exists(file_path):
        continue
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    to_add = {}
    for k, v in kvs.items():
        if f"'{k}':" not in content and f'"{k}":' not in content:
            to_add[k] = v

    if not to_add:
        print(f"{lang}: All extra keys already present.")
        continue

    idx = content.rfind('};')
    if idx == -1:
        continue

    new_entries = "\n  // Government Flow Extra Commercial & Slot Keys\n"
    for k, v in to_add.items():
        v_escaped = v.replace("'", "\\'")
        new_entries += f"  '{k}': '{v_escaped}',\n"

    new_content = content[:idx] + new_entries + content[idx:]
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(new_content)
    print(f"{lang}: Added {len(to_add)} extra keys successfully.")
