#!/usr/bin/env python3
"""Numbers of the campaign on 150 work chips and the exam. All inputs are ESTIMATES except where noted. Way 2 is campaign.awk."""
from math import comb


def bound(bad, n):
    """Highest share of failing chips still compatible, at 95%, with `bad` failures in n chips never seen (binomial)."""
    lo, hi = 0.0, 1.0
    for _ in range(60):
        p = (lo + hi) / 2
        seen = sum(comb(n, k) * p**k * (1 - p)**(n - k) for k in range(bad + 1))
        lo, hi = (p, hi) if seen > 0.05 else (lo, p)
    return 100 * lo


for bad, n in ((0, 60), (1, 60), (0, 12), (0, 100), (0, 300)):
    print(f"bound,{bad} of {n},{bound(bad, n):.1f}%")
second = 100 * (1 - (1 - 0.95 ** 0.5) ** (1 / 60))           # passed at the second try: the 5% is split in two
print(f"bound,0 of 60 at the second exam,{second:.1f}%")
print(f"bound,0 of 8 large at the second exam,{bound(0, 8):.1f}%,with the split {100 * (1 - (1 - 0.95 ** 0.5) ** (1 / 8)):.1f}%")
alarm = 100 * sum(comb(25, k) * (1 / 3) ** k * (2 / 3) ** (25 - k) for k in range(13, 26))
print(f"alarm,more than 12 stops of 25 if the true share is 1 in 3,{alarm:.0f}%")


def at_most_one(n, q):
    return 100 * ((1 - q) ** n + n * q * (1 - q) ** (n - 1))


for rate in (1, 2, 3, 5, 10):           # chance of at most 1 stop, by true share of chips that stop
    print(f"pass,{rate}% stop,gate of 50 {at_most_one(50, rate / 100):.0f}%,exam of 60 {at_most_one(60, rate / 100):.0f}%")
# (chips, share that stops at first run, large among those that stop): assumed; half a day per cause, two days if large
for name, waves in (("plan", ((25, 32, 2), (75, 12, 0), (50, 2, 0))), ("trouble", ((25, 32, 2), (75, 30, 0), (50, 20, 2)))):
    stops = sum(n * s / 100 for n, s, _ in waves)
    large = sum(b for _, _, b in waves)
    print(f"fix,{name},{stops:.0f} chips stop,{large} large,{(stops - large) / 2 + large * 2:.0f} days")
MIX = {"first25": (3, 18, 4), "work": (20, 122, 8), "exam": (0, 48, 12), "reserve": (0, 52, 8), "sample": (4, 18, 8)}


def hours(mix):
    return mix[0] * 0.25 + mix[1] * 0.5 + mix[2] * 3


rest = hours(MIX["work"]) - hours(MIX["first25"])
print(f"prepare,first 25 {hours(MIX['first25']) / 8:.1f} days,other 125 {rest / 16:.1f} days with 2 threads,exam and reserve {(hours(MIX['exam']) + hours(MIX['reserve'])) / 16:.1f} days with 2 threads")
ONE = (1.98 + 300 * 0.08 / 730 + 0.005) / 1.0855 * 1.22     # euro/hour, as quota32.py
EIGHT = 15.84 / 1.0855 * 1.22                                # euro/hour, f2.48xlarge


def fpga(*mixes):
    """Large chips: 20 minutes on 8 FPGAs. The others: 10 minutes on 1 FPGA."""
    return sum((MIX[m][0] + MIX[m][1]) / 6 * ONE + MIX[m][2] / 3 * EIGHT for m in mixes)


plan = fpga("work", "exam", "sample")
more = fpga("reserve", "sample")
print(f"fpga,{plan:.0f} euro,with second exam {plan + more:.0f},cap {1.6 * (plan + more):.0f}")
