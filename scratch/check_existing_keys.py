with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    for line in f:
        l = line.strip()
        for k in ["police", "towing", "hospital", "commercial_driver", "on_duty", "off_duty", "on_break", "doc_valid", "exp_prefix", "mins_suffix", "just_now"]:
            if f"'{k}'" in l or f"'{k}_" in l:
                print(l)
