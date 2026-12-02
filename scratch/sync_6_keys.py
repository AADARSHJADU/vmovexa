import re

extra_keys = {
    'bn_in': {
        'choose_gallery_desc': 'ফটো গ্যালারি থেকে ছবি নির্বাচন করুন',
        'take_photo_desc': 'ক্যামেরা দিয়ে ছবি তুলুন',
        'tap_map_to_set_location': 'ঘটনার অবস্থান সেট করতে মানচিত্রের যেকোনো স্থানে ট্যাপ করুন',
        'upload_pdf_doc_desc': 'PDF, JPG, PNG, DOC (সর্বোচ্চ ১০MB)',
        'choose_document_file': 'নথি / PDF ফাইল নির্বাচন করুন',
        'driver_contact_not_available': 'চালকের যোগাযোগের নম্বর উপলব্ধ নেই',
    },
    'te_in': {
        'choose_gallery_desc': 'ఫోటో గ్యాలరీ నుండి చిత్రాన్ని ఎంచుకోండి',
        'take_photo_desc': 'కెమెరాతో ఫోటో తీయండి',
        'tap_map_to_set_location': 'సంఘటన స్థలాన్ని గుర్తించడానికి మ్యాప్‌పై ఎక్కడైనా నొక్కండి',
        'upload_pdf_doc_desc': 'PDF, JPG, PNG, DOC (గరిష్టం 10MB)',
        'choose_document_file': 'పత్రం / PDF ఫైల్‌ను ఎంచుకోండి',
        'driver_contact_not_available': 'డ్రైవర్ సంప్రదింపు సంఖ్య అందుబాటులో లేదు',
    },
    'mr_in': {
        'choose_gallery_desc': 'फोटो गॅलरीमधून प्रतिमा निवडा',
        'take_photo_desc': 'कॅमेऱ्याने फोटो घ्या',
        'tap_map_to_set_location': 'घटनेचे ठिकाण चिन्हांकित करण्यासाठी नकाशावर कुठेही टॅप करा',
        'upload_pdf_doc_desc': 'PDF, JPG, PNG, DOC (कमाल 10MB)',
        'choose_document_file': 'कागदपत्र / PDF फाइल निवडा',
        'driver_contact_not_available': 'चालकाचा संपर्क क्रमांक उपलब्ध नाही',
    },
    'ta_in': {
        'choose_gallery_desc': 'புகைப்பட கேலரியில் இருந்து படத்தை தேர்ந்தெடுக்கவும்',
        'take_photo_desc': 'கேமராவைப் பயன்படுத்தி புகைப்படம் எடுக்கவும்',
        'tap_map_to_set_location': 'சம்பவ இடத்தை பின் செய்ய வரைபடத்தில் எங்கு வேண்டுமானாலும் தட்டவும்',
        'upload_pdf_doc_desc': 'PDF, JPG, PNG, DOC (அதிகபட்சம் 10MB)',
        'choose_document_file': 'ஆவணம் / PDF கோப்பைத் தேர்ந்தெடுக்கவும்',
        'driver_contact_not_available': 'ஓட்டுநரின் தொடர்பு எண் கிடைக்கவில்லை',
    },
    'gu_in': {
        'choose_gallery_desc': 'ફોટો ગેલેરીમાંથી છબી પસંદ કરો',
        'take_photo_desc': 'કેમેરાનો ઉપયોગ કરીને ફોટો લો',
        'tap_map_to_set_location': 'ઘટના સ્થળ પિન કરવા માટે નકશા પર ગમે ત્યાં ટેપ કરો',
        'upload_pdf_doc_desc': 'PDF, JPG, PNG, DOC (મહત્તમ 10MB)',
        'choose_document_file': 'દસ્તાવેજ / PDF ફાઇલ પસંદ કરો',
        'driver_contact_not_available': 'ડ્રાઇવરનો સંપર્ક નંબર ઉપલબ્ધ નથી',
    },
    'kn_in': {
        'choose_gallery_desc': 'ಫೋಟೋ ಗ್ಯಾಲರಿಯಿಂದ ಚಿತ್ರವನ್ನು ಆಯ್ಕೆಮಾಡಿ',
        'take_photo_desc': 'ಕ್ಯಾಮೆರಾ ಬಳಸಿ ಫೋಟೋ ತೆಗೆಯಿರಿ',
        'tap_map_to_set_location': 'ಘಟನೆಯ ಸ್ಥಳವನ್ನು ಗುರುತಿಸಲು ನಕ್ಷೆಯಲ್ಲಿ ಎಲ್ಲಿಯಾದರೂ ಟ್ಯಾಪ್ ಮಾಡಿ',
        'upload_pdf_doc_desc': 'PDF, JPG, PNG, DOC (ಗರಿಷ್ಠ 10MB)',
        'choose_document_file': 'ದಾಖಲೆ / PDF ಫೈಲ್ ಆಯ್ಕೆಮಾಡಿ',
        'driver_contact_not_available': 'ಚಾಲಕರ ಸಂಪರ್ಕ ಸಂಖ್ಯೆ ಲಭ್ಯವಿಲ್ಲ',
    },
    'ml_in': {
        'choose_gallery_desc': 'ഫോട്ടോ ഗാലറിയിൽ നിന്ന് ചിത്രം തിരഞ്ഞെടുക്കുക',
        'take_photo_desc': 'ക്യാമറ ഉപയോഗിച്ച് ഫോട്ടോ എടുക്കുക',
        'tap_map_to_set_location': 'സംഭവ സ്ഥലം പിൻ ചെയ്യാൻ മാപ്പിൽ എവിടെയെങ്കിലും ടാപ്പ് ചെയ്യുക',
        'upload_pdf_doc_desc': 'PDF, JPG, PNG, DOC (പരമാവധി 10MB)',
        'choose_document_file': 'രേഖ / PDF ഫയൽ തിരഞ്ഞെടുക്കുക',
        'driver_contact_not_available': 'ഡ്രൈവറുടെ കോൺടാക്റ്റ് നമ്പർ ലഭ്യമല്ല',
    },
    'pa_in': {
        'choose_gallery_desc': 'ਫੋਟੋ ਗੈਲਰੀ ਵਿੱਚੋਂ ਚਿੱਤਰ ਚੁਣੋ',
        'take_photo_desc': 'ਕੈਮਰੇ ਨਾਲ ਫੋਟੋ ਲਓ',
        'tap_map_to_set_location': 'ਘਟਨਾ ਸਥਾਨ ਸੈੱਟ ਕਰਨ ਲਈ ਨਕਸ਼ੇ \'ਤੇ ਕਿਤੇ ਵੀ ਟੈਪ ਕਰੋ',
        'upload_pdf_doc_desc': 'PDF, JPG, PNG, DOC (ਵੱਧ ਤੋਂ ਵੱਧ 10MB)',
        'choose_document_file': 'ਦਸਤਾਵੇਜ਼ / PDF ਫਾਈਲ ਚੁਣੋ',
        'driver_contact_not_available': 'ਡਰਾਈਵਰ ਦਾ ਸੰਪਰਕ ਨੰਬਰ ਉਪਲਬਧ ਨਹੀਂ ਹੈ',
    },
}

for loc, kvs in extra_keys.items():
    path = f'lib/app/translations/locales/{loc}.dart'
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # insert before the last closing '};'
    lines_to_add = []
    for k, v in kvs.items():
        val_escaped = v.replace("'", "\\'")
        lines_to_add.append(f"  '{k}': '{val_escaped}',")
    
    insert_str = "\n".join(lines_to_add) + "\n"
    
    last_brace_idx = content.rfind('};')
    if last_brace_idx != -1:
        new_content = content[:last_brace_idx] + insert_str + content[last_brace_idx:]
        with open(path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"Updated {loc}.dart with {len(kvs)} keys")
    else:
        print(f"Could not find closing brace in {loc}.dart")
