"""What the exchange costs if the receiver reads the lines of a batch without first reading the bell (idea 2 of docs/rtl-fpga/speed-ideas/IDEE.md).

Counts only cycles on the road "last value sent, journey, use in the other FPGA": last send + latency + exchange, as the compiler does. The
journey loses at most one read of one line: 288 cycles with the delays measured on one FPGA, 288 x 1.5 + 101 with those estimated for eight.
The read is measured; that skipping it saves all of it is a model (no rereads counted). Usage: python3 no_bell.py numbers.csv
"""
import csv
import sys

N = {r['name']: float(r['value']) for r in csv.DictReader(open(sys.argv[1]))}
budget = N['clock_mhz'] * 1000 / (N['goal'] * N['verilator_khz'])
bell = {'one': N['read_one_line'], 'eight': N['read_one_line'] * N['slow_eight'] + N['other_socket']}
print(f'budget {budget:.0f} cycles; bell read: one FPGA {bell["one"]:.0f}, eight {bell["eight"]:.0f}')
for delays in ('one', 'eight'):
    for inside in ('inside_low', 'inside_high'):
        today = N['transport_' + delays] + N[inside]
        new = today - bell[delays]
        print(f'delays {delays}|{inside}|exchange today {today:.0f}|without the bell {new:.0f}|last send allowed today {budget - today - N["latency"]:.0f}|without the bell {budget - new - N["latency"]:.0f}')
high = N['transport_eight'] + N['inside_high']
for name, x in (('exchange today', high), ('without the bell, saving of one FPGA', high - bell['one']), ('without the bell, saving for eight', high - bell['eight']),
                ('older exchange without the bell, saving for eight', N['exchange_old'] - bell['eight'])):
    print(f'last send {N["last_send"]:.0f}|{name} {x:.0f}|exchange road {N["last_send"] + N["latency"] + x:.0f}')
