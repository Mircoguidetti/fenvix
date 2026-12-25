"""Idea 3, a weak hint from two points: if the last send is D waits of L cycles plus a part C that does not depend on L, then
14 D + C = the last send at 14 stages and 5 D + C = the one at 5 stages. The two points come from different splits and exchanges.
Usage: python3 late_send.py SEND_5 SEND_14 [SEND_14 ...]"""
import sys

five = float(sys.argv[1])
for old in map(float, sys.argv[2:]):
    d = (old - five) / 9
    print(f'14 stages {old:.0f}, 5 stages {five:.0f}: the send leaves {100 * (1 - five / old):.0f} % earlier (the wait is 64 % shorter); waits in a row {d:.0f}, part that stays {five - 5 * d:.0f} cycles')
