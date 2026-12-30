# The only place with the times of the trip run (minutes). Read by run.sh, on_machine.sh, cost.py and cost.awk. Fixed format: NAME=number, one per line.
# tests/kit.py checks that the steps of on_machine.sh, all at their maximum, fit in CAP_MIN.
CAP_MIN=60
START_MAX_MIN=15
TYPICAL_MIN=25
HOLD_MIN=25
FETCH_MIN=3
GIT_MIN=6
SDK_MIN=8
GCC_MIN=2
IMAGE_MIN=1
MEASURE_MIN=3
TRIP_MIN=12
