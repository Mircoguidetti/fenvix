"""How far the schedules with the lane are from their own bound (fields vcpl and limite of lab/rtl-fpga/corsia-lr10/risultati/p*-k315-N4-s*.json).
Usage: python3 bound_gap.py ../corsia-lr10/risultati"""
import glob
import json
import sys

gaps = []
for f in sorted(glob.glob(sys.argv[1] + '/p*-k315-N4-s*.json')):
    d = json.load(open(f))
    if d.get('corsia') and 'vcpl' in d and 'limite' in d:
        gaps.append(100 * (d['vcpl'] - d['limite']) / d['limite'])
print(f'{len(gaps)} schedules with the lane, 315 cores: from {min(gaps):.1f} to {max(gaps):.1f} % above their bound')
