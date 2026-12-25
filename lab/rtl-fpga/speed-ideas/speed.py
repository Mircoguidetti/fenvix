"""Cycles of the engine per chip cycle -> times Verilator (19.96 kHz, measured), at 250 and 229.9 MHz, as the compiler gives them and with the
received words that are not in the program yet (x 1.024 and x 1.07, lavori-lanciabili/road/road_numbers.csv). Usage: python3 speed.py CYCLES [...]"""
import sys

for c in map(float, sys.argv[1:]):
    print(f'{c:.0f} cycles|' + '|'.join(f'{name}: {250e3 / (c * r) / 19.96:.2f}x at 250 MHz, {229.9e3 / (c * r) / 19.96:.2f}x at 229.9'
                                        for name, r in (('as compiled', 1.0), ('received words 2.4 %', 1.024), ('received words 7 %', 1.07))))
