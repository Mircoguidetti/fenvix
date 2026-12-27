#!/usr/bin/env python3
"""Numbers for the pre-silicon direction question. Usage: python3 -I calc.py > calc.txt
Second independent implementation: calc.awk. compare.sh checks that the two outputs are equal."""
import csv
import os
import statistics

HERE = os.path.dirname(os.path.abspath(__file__))
V = {}
for line in open(os.path.join(HERE, 'inputs.txt')):
    if line.strip() and not line.startswith('#'):
        name, value, *_ = line.rstrip('\n').split(';')
        V[name] = float(value)


def rows(path, delimiter=';'):
    with open(os.path.join(HERE, path), newline='') as f:
        return list(csv.DictReader(f, delimiter=delimiter))


print('1. seconds per workload')
engines = [n for n in V if n.startswith('S_')]
for w in (n for n in V if n.startswith('W_')):
    print(w[2:], *(f'{e[2:]}={V[w] / V[e]:.1f}' for e in engines))

print('2. language model')
macs = V['L_copies'] * V['L_macs']
for use in ('high', 'low'):
    token = V['L_params'] / (macs * V['L_use_' + use])
    for e in ('S_ours8', 'S_emul'):
        s = token / V[e]
        print(use, e[2:], f'cycles_per_token={token:.0f} token_s={s:.1f} layer_s={s / V["L_layers"]:.2f}',
              f'prompt_min={s * V["L_prompt"] / 60:.1f} million_days={s * V["L_million"] / 86400:.0f}')
print(f'model_MB={V["L_params"] / 1e6:.0f} layer_MB={V["L_params"] / V["L_layers"] / 1e6:.0f}',
      f'engine_ceiling_all_cores_MB={(V["L_memory_MiB"] - V["L_program_MiB"]) * 2 ** 20 / 1e6:.0f}')

print('3. software tests published for OpenTitan with VCS')
tests = rows('../obiettivo-uvm/vcs_public.csv')
cycles = [float(t['simulated_ms']) * 1e5 for t in tests]
hours = [float(t['hours']) for t in tests]
software = sum(t['test'].startswith(('chip_sw_', 'rom_e2e_')) for t in tests)
print(f'tests={len(tests)} software={software} vcs_hours={sum(hours):.1f} cycles={sum(cycles):.0f}',
      f'median_cycles_per_s={statistics.median(c / h / 3600 for c, h in zip(cycles, hours)):.0f}')
for speed in (20000, V['S_vot'], V['S_ours8']):
    run = sum(cycles) / speed
    print(f'at={speed:.0f} run_min={run / 60:.1f} with_one_compilation_min={(run + V["B_ours"]) / 60:.1f}')

print('4. companies designing AI chips outside China')
companies = [c for c in rows('../mercato/dati/gruppi-per-azienda.csv') if c['zona'] == 'fuori' and c['ia'] == 's']
SOURCES = ('verilator', 'cocotb', 'uvm', 'sim_comm', 'emulatore', 'fpga')
known = [c for c in companies if any(c[s] != 'n' for s in SOURCES)]           # 'n' = no source read
hardware = [c for c in known if c['emulatore'] == '1' or c['fpga'] == '1']
paid = [c for c in known if c['uvm'] == '1' or c['sim_comm'] == '1']
print(f'all={len(companies)} with_source={len(known)} emulator_or_fpga={len(hardware)}',
      f'uvm_or_paid={len(paid)} both={sum(c in hardware for c in paid)}')

print('5. the other engine')
raw = V['C_vu47p_cells'] / V['C_vp1902_cells'] * V['C_vp1902_gates']
net = raw * V['C_shell_keep']
print(f'gates_per_fpga_M={raw / 1e6:.1f} after_shell_M={net / 1e6:.1f} fpgas_for_big_chip={V["C_big_low"] / net:.0f}')
print(f'ours8_fpgas_for_big_chip={8 * V["C_big_low"] / V["C_ours8_high"] / 1e6:.0f}',
      f'exchange_limit_kHz={V["X_clock"] / V["X_high"] / 1e3:.0f}-{V["X_clock"] / V["X_low"] / 1e3:.0f}')
for k in ('low', 'high'):
    print(k, f'days={V["P_days_" + k]:.0f} syntheses_eur={V["P_syn_" + k] * V["P_syn_eur_" + k]:.0f}',
          f'f2_usd={V["P_f2_hours_" + k] * V["P_f2_usd"]:.0f}')

print('6. money')
margin = V['M_price'] - V['M_aws']
print(f'margin_per_hour={margin:.2f} hours_for_target={V["M_target"] / margin:.0f}',
      f'machines_always_on={V["M_target"] / margin / 8760:.1f}')

print('7. saving on one waited test, 8 FPGAs, paid simulator')


def office(t):
    """Office hours (9-17, Monday-Friday) between Monday midnight and hour t."""
    week, rest = divmod(t, 168)
    day, hour = divmod(rest, 24)
    return week * 40 + min(day, 5) * 8 + (min(max(hour - 9, 0), 8) if day < 5 else 0)


def cost(starts, build, run, rate, runs):
    b = build / 3600 / runs
    lost = sum(office(s + b + run) - office(s) for s in starts) / len(starts)
    return b * V['T_machine'] + run * rate + V['T_wait'] * V['T_eng'] * lost


NINE, DAY = [9], [24 * d + h for d in range(5) for h in range(9, 17)]
for hours in (2.25, 8):
    for runs in (1, 10):
        for speed in (5.5, 4, 2.8):
            out = []
            for starts in (NINE, DAY):
                for lic in (V['T_lic_low'], V['T_lic_high']):
                    old = cost(starts, V['B_vcs'], hours, V['T_core'] + lic, runs)
                    new = cost(starts, V['B_ours'], hours / speed, V['M_aws'] + V['M_price'] + lic, runs)
                    out.append(100 * (1 - new / old))
            print(f'hours={hours:g} runs={runs} speed={speed:g} at9={out[0]:.0f}..{out[1]:.0f} day={out[2]:.0f}..{out[3]:.0f}')

print('8. same test, 1 FPGA, paid simulator')
for runs in (1, 10):
    for speed in (4, 2.8):
        out = []
        for starts in (NINE, DAY):
            for lic in (V['T_lic_low'], V['T_lic_high']):
                old = cost(starts, V['B_vcs'], 2.25, V['T_core'] + lic, runs)
                new = cost(starts, V['B_ours'], 2.25 / speed, V['M_aws1'] + V['M_price1'] + lic, runs)
                out.append(100 * (1 - new / old))
        print(f'hours=2.25 runs={runs} speed={speed:g} at9={out[0]:.0f}..{out[1]:.0f} day={out[2]:.0f}..{out[3]:.0f}')

print('9. ten programs of 2.25 h launched together at 9, speed 5.5 on 8 FPGAs, dollars')
for lic in (V['T_lic_low'], V['T_lic_high']):
    seat = V['T_core'] + lic
    ours = cost(NINE, V['B_ours'], 22.5 / 5.5, V['M_aws'] + V['M_price'] + lic, 1)
    print(f'license={lic:g} one_license={cost(NINE, V["B_vcs"], 22.5, seat, 1):.0f}',
          f'ten_licenses={cost(NINE, V["B_vcs"], 2.25, 10 * seat, 1):.0f} ours={ours:.0f}')

print('10. engine 5.5, 8 h launched at 9 and all day, 8 FPGAs, against the paid simulator of today with its bench of today')
for share in (0.2, 0.5):
    for lighter in (1, 4):
        speed = 1 / (share / lighter + (1 - share) / 5.5)
        out = [100 * (1 - cost(starts, V['B_ours'], 8 / speed, V['M_aws'] + V['M_price'] + lic, 1)
                      / cost(starts, V['B_vcs'], 8, V['T_core'] + lic, 1))
               for starts in (NINE, DAY) for lic in (V['T_lic_low'], V['T_lic_high'])]
        print(f'bench={share:g} lighter={lighter} speed={speed:.2f} at9={out[0]:.0f}..{out[1]:.0f} day={out[2]:.0f}..{out[3]:.0f}')

print('11. other checks')
print(f'other_engine_8_fpgas_M={8 * net / 1e6:.0f}',
      f'emulator_cost_ratio={V["E_low"] * V["S_ours8"] / V["E_goal"]:.3f}-{V["E_high"] * V["S_ours8"] / V["E_goal"]:.2f}')
