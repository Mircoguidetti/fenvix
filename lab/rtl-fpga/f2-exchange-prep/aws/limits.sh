# The only place with the times and prices of a long run on one f2.6xlarge (minutes; docs/rtl-fpga/f2-exchange-prep/PIANO.md §2).
# Read by launch.sh, collect.sh, on_machine.sh (at the commit, checked by sha256), cost.py and cost.awk. Fixed format: NAME=number, one per line.
# CAP_MIN >= PREP_MAX_MIN + RUN_MAX_MIN + SAVE_MAX_MIN + HOLD_MIN + 15, a multiple of 5, at most 1440: above 24 hours an alarm made of
# 5-minute periods is refused by CloudWatch (PutMetricAlarm: "can't be longer than one day" for periods under one hour).
CAP_MIN=1330
START_MAX_MIN=15
PREP_MAX_MIN=45
RUN_MAX_MIN=1200
SAVE_MAX_MIN=10
STALL_MIN=20
PARTIAL_EVERY_MIN=60
OFF_AFTER_MIN=10
HOLD_MIN=60
