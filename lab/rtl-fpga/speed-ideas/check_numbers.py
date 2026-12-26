"""A net against numbers written by hand: every number of the sheet must appear somewhere in a printed result, in one of the csv files or in
cited.csv (numbers taken from other files of the repository, each with its file). It does NOT prove that a number is the right one for its
sentence: a wrong number that appears elsewhere in the results passes. Numbers inside `code`, whole numbers under 100 (stages, counts, days)
and dates are not looked at. A number it cannot read, and a row of cited.csv that the sheet no longer uses, are errors too.
Usage: python3 check_numbers.py ../../../docs/rtl-fpga/speed-ideas/IDEE.md        exit 1 and the list if some number has no source"""
import glob
import os
import re
import sys

here = os.path.dirname(os.path.abspath(__file__))


BAD = []


def numbers(text, italian):
    out = set()
    before = r'(?<![\w.,])' if italian else r'(?<![\w.])'
    for m in re.finditer(before + r'\d[\d.,]*\d|' + before + r'\d', text):
        t = m.group(0)
        if italian:
            t = t.replace('.', '').replace(',', '.')
        else:
            t = t.rstrip('.').replace(',', '') if re.fullmatch(r'\d{1,3}(,\d{3})+', t) else t.rstrip('.,')
        try:
            out.add(float(t))
        except ValueError:
            BAD.append(m.group(0))
    return out


sheet = open(sys.argv[1], encoding='utf-8').read()
sheet = re.sub(r'`[^`]*`', ' ', sheet)
sheet = re.sub(r'\d{1,2}/\d{1,2}(/\d{4})?', ' ', sheet)
have = set()
for f in glob.glob(os.path.join(here, 'results', '*.txt')) + glob.glob(os.path.join(here, '*.csv')):
    have |= numbers(open(f).read().replace(',', ' , ') if f.endswith('.csv') else open(f).read(), False)
BAD.clear()
in_sheet = numbers(sheet, True)
missing = sorted(n for n in in_sheet if not (n < 100 and n == int(n)) and n not in have)
cited = [float(line.split(',')[0]) for line in open(os.path.join(here, 'cited.csv')).read().splitlines()[1:]]
unused = [n for n in cited if n not in in_sheet]
print(f'{len(missing)} numbers of the sheet without a source: {" ".join(f"{n:g}" for n in missing)}')
if BAD or unused:
    print(f'numbers that cannot be read: {" ".join(BAD) or "none"}; rows of cited.csv not in the sheet: {" ".join(f"{n:g}" for n in unused) or "none"}')
sys.exit(1 if missing or BAD or unused else 0)
