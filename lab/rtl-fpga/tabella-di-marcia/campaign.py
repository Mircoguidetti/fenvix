#!/usr/bin/env python3
"""Numbers of the campaign on 300 chips. All inputs are ESTIMATES except where noted. Way 2 is campaign.awk."""
from math import comb


def bound(bad, n):
    """Highest share of failing chips still compatible, at 95%, with `bad` failures in n chips never seen (binomial)."""
    lo, hi = 0.0, 1.0
    for _ in range(60):
        p = (lo + hi) / 2
        seen = sum(comb(n, k) * p**k * (1 - p)**(n - k) for k in range(bad + 1))
        lo, hi = (p, hi) if seen > 0.05 else (lo, p)
    return 100 * lo


for bad, n in ((0, 100), (2, 100), (0, 200), (2, 200), (0, 300)):
    print(f"bound,{bad} of {n},{bound(bad, n):.2f}%")
for rate in (1, 2, 3, 5, 10):           # chance that at most 2 of 100 new chips stop, by true share of chips that stop
    q = rate / 100
    print(f"pass,{rate}% stop,{100 * sum(comb(100, k) * q**k * (1 - q)**(100 - k) for k in range(3)):.0f}%")
# chips that stop at first run, wave by wave (25, 75, 100, 100 chips): assumed shares
for name, shares in (("plan", (32, 15, 8, 2)), ("trouble", (32, 30, 20, 10))):
    stops = sum(n * s / 100 for n, s in zip((25, 75, 100, 100), shares))
    print(f"fix,{name},{stops:.0f} chips stop,{stops / 2:.0f} days at half a day each")
print(f"prepare,275 chips,{275 * 0.25 / 8:.1f} days,200 chips,{200 * 0.25 / 8:.1f} days")
ONE = (1.98 + 300 * 0.08 / 730 + 0.005) / 1.0855 * 1.22     # euro/hour, as quota32.py
EIGHT = 15.84 / 1.0855 * 1.22                                # euro/hour, f2.48xlarge


def fpga(chips):
    """1 chip in 20 needs 8 FPGAs for 20 minutes, the others 1 FPGA for 10 minutes."""
    return chips * 19 / 20 * 10 / 60 * ONE + chips / 20 * 20 / 60 * EIGHT


plan = fpga(300 + 100 + 50)              # work chips, exam, sample of 50 repeated after the last fix
more = fpga(100 + 50)                    # second exam and its sample
print(f"fpga,{plan:.0f} euro,with second exam {plan + more:.0f},cap {1.6 * (plan + more):.0f}")
