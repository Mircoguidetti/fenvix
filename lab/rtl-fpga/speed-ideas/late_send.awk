# Second way for late_send.py. Usage: awk -v five=698 -v old="940 1168" -f late_send.awk
BEGIN { n = split(old, O, " "); for (i = 1; i <= n; i++) { d = (O[i] - five) / (14 - 5)
  printf "14 stages %d, 5 stages %d: the send leaves %.0f %% earlier (the wait is 64 %% shorter); waits in a row %.0f, part that stays %.0f cycles\n", O[i], five, 100 - 100 * five / O[i], d, five - 5 * d } }
