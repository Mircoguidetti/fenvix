#!/bin/bash
# The lines of the logs that table.py reads, in one file.   bash save.sh LOG... > FILE
for log in "$@"; do sed -E 's/^[0-9T:.-]+Z //' "$log" | grep -E '^COMPILER |^[0-9a-f]{64}  .*split.json$|^3 levels|^RESULT |^EQUAL |^68 early reads|not made|different' ; done | sed -E 's/^COMPILER //'
