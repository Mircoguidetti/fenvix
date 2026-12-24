# keeps only what does not name a ChiBench file: names of that collection are removed before anything is written
import sys,re
for l in sys.stdin:
    l=re.sub(r'^\S+Z ','',l.rstrip('\n'))
    if re.search(r'chibench|database',l,re.I):
        m=re.search(r'\| ([a-z ]+): ',l); print('CHIBENCH |',m.group(1) if m else '?'); continue
    if re.match(r'(CASE|COUNT|TOTAL|REASON|MUTANT)',l) or 'exit code' in l or 'known' in l[:20] or 'imeout' in l[:200] and len(l)<200: print(l[:420])
