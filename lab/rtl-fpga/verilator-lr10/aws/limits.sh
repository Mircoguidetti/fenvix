# The only place of the machines allowed and of the times of the run (minutes since the machine was started). Read by launch.sh, collect.sh,
# on_machine.sh (which downloads it at the commit and checks its sha256), cost.py and cost.awk. Fixed format: NAME=value, one per line.
# ALLCORES_MIN: typical minutes of the last stage (PIANO-97-CORE.md), on top of TYPICAL_MIN; it ends at FINAL_END too, so the ceiling does not move.
# BUILD_END..FINAL_END: when each stage is stopped, so that the five final runs always have their time (PIANO.md, section 3 point 5).
TYPES=c7i.16xlarge,c8a.16xlarge,c8i.16xlarge
CEILING_MIN=330
START_MIN=15
EARLY_MIN=140
TYPICAL_MIN=180
ALLCORES_MIN=19
LAST_MIN=290
SETUP_END_MIN=25
BUILD_END_MIN=125
SCAN_END_MIN=165
SELECT_END_MIN=195
OPTIONS_END_MIN=250
FINAL_END_MIN=283
RUN_MAX_S=360
DISK_GB=100
