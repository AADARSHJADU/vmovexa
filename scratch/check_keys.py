with open('lib/app/translations/locales/en_us.dart', 'r', encoding='utf-8') as f:
    text = f.read()
import re
for m in re.finditer(r'[\'\"]([^\'\"]*(?:pagination|of|refresh|preset)[^\'\"]*)[\'\"]\s*:', text, re.IGNORECASE):
    print(m.group(1))
