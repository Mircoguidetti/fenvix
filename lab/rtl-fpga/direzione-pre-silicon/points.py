#!/usr/bin/env python3
"""Benchmarks on the engine and value of months: numbers for PUNTI-APERTI.md. Usage: python3 -I points.py > points.txt
Second implementation: points.awk. compare.sh runs both."""
import os

v = {}
for line in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'points_inputs.txt')):
    if line.strip() and not line.startswith('#'):
        name, value = line.split(';')[:2]
        v[name] = float(value)

print('1. one ResNet50 image')
run = v['resnet'] / v['target']
print(f'ours_min={run / 60:.1f} ours_with_compilation_min={(run + v["build"]) / 60:.1f}')
for tiles in (4, 8):
    print(f'verilator_{tiles}_tiles_h={v["resnet"] / v[f"ver{tiles}_high"] / 3600:.1f}-{v["resnet"] / v[f"ver{tiles}_low"] / 3600:.1f}')
print(f'best_verilator_min={v["resnet"] / v["best"] / 60:.0f}')
print(f'firesim_s={v["resnet"] / v["firesim"]:.1f}')
for tiles in (4, 8):
    ops = v[f'ops{tiles}'] / 1e6
    print(f'{tiles}_tiles_million_gates={ops * v["gates_op_low"]:.1f}-{ops * v["gates_op_high"]:.1f}')
print(f'one_layer_s={v["layer_low"] / v["target"]:.2f}-{v["layer_high"] / v["target"]:.2f}')

print('2. external memory seen from the engine')
cycle_us = 1e6 / v['target']
read_us = v['host_read_cycles'] / v['host_read_hz'] * 1e6
print(f'chip_cycle_us={cycle_us:.1f} read_us={read_us:.2f} reads_in_a_row_per_cycle={cycle_us / read_us:.0f}',
      f'needed_MB_s={v["hbm_bytes_s"] / v["chip_hz"] * v["target"] / 1e6:.0f}')
one_fpga = v['cores'] // v['one_in'] * v['core_memory']
print(f'memory_8_fpgas_MB={8 * one_fpga / 1e6:.0f} biggest_single_memory_MB={one_fpga / 1e6:.1f}')

print('3. value of one month, million dollars')
for team in ('team_small', 'team_mid'):
    print(f'{team}={v[team] * v["engineer_hour"] * v["hours_month"] / 1e6:.2f}')
print(f'burn={v["burn"]:.0f}')

for team in ('team_small', 'team_mid'):
    print(f'{team}_average_salary={v[team] * v["average_hour"] * v["hours_month"] / 1e6:.2f}')
print('months_over_price=' + '-'.join(f'{x * 1e6 / (730 * v["price"]):.0f}' for x in (v['team_small'] * v['engineer_hour'] * v['hours_month'] / 1e6, v['burn'])))

print('4. what we would earn, one machine always on')
hours = 8760 / 12
print(f'month_revenue={hours * v["price"]:.0f} month_margin={hours * (v["price"] - v["aws"]):.0f}',
      f'campaign_revenue={v["months"] * hours * v["price"]:.0f} campaign_margin={v["months"] * hours * (v["price"] - v["aws"]):.0f}')

print('5. minutes for the first three runs on one compilation')
for n in (1, 2, 3):
    print(f'{n}: ours={(v["build"] + n * run) / 60:.0f} best_verilator_without_its_compilation={n * v["resnet"] / v["best"] / 60:.0f}')
