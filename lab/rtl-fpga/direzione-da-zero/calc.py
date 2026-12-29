"""Size of AI chips in FPGAs, buyers and money for the "software before the chip" idea, judged from zero."""
import csv

ROOT = '../mercato/dati/'
CENSUS = '../../../docs/rtl-fpga/aziende-ai-revisione/dati/censimento.csv'
BIG = {'Samsung', 'Toshiba', 'Arm', 'Synopsys', 'Cadence', 'Nvidia', 'AMD', 'Qualcomm', 'IBM', 'Intel (Gaudi/Habana)'}


def rows(path):
    with open(path) as f:
        return [line.rstrip('\n').split(';') for line in f if line.strip() and not line.startswith('#')]


v = {r[0]: float(r[1]) for r in rows('inputs.txt')}

print('1. size')
tile = [v['tile_ops'] * v[k] / 1e6 for k in ('gates_op_high', 'gates_op_low')]
tile_tops = 2 * v['tile_macs'] * v['chip_ghz'] / 1000
one = [v['fpga_gates'] / t * tile_tops for t in tile]
proven = v['proven_tiles'] * tile_tops
box = [v['box_gates'] / t * tile_tops for t in tile]
print(f'one_fpga_tops={one[0]:.1f}-{one[1]:.1f} proven={proven:.1f}')
print(f'eight_fpga_tops={one[0] * v["fpgas"]:.0f}-{one[1] * v["fpgas"]:.0f} proven={proven * v["fpgas"]:.0f}')
print(f'box_tops={box[0]:.0f}-{box[1]:.0f}')
sram = v['groq_sram_mib'] * 2**20 * 8 * v['bit_transistors'] / 1e6
groq = (v['groq_transistors'] - sram) / v['gate_transistors']
print(f'groq_logic_gates_M={groq:.0f} fpgas={groq / v["fpga_gates"]:.0f}')
for company, chip, tops, cores, _ in rows('chips.txt'):
    tops = float(tops)
    size = 'one' if tops <= one[1] else 'eight' if tops <= one[1] * v['fpgas'] else 'more'
    print(f'{company},{chip}: {tops:g} TOPS -> {size}; box={"yes" if tops <= box[1] else "no"}; one core {tops / float(cores):g}')
least = {}
for company, _, tops, *_ in rows('chips.txt'):
    least[company] = min(float(tops), least.get(company, 1e9))
for name, limit in (('high', one[1]), ('low', one[0]), ('proven', proven)):
    a = sum(t <= limit for t in least.values())
    b = sum(limit < t <= limit * v['fpgas'] for t in least.values())
    print(f'smallest chip, {name} limit: one={a} eight={b} more={len(least) - a - b}')

print('2. AI companies outside China, no large groups, none bought or closed')
segment = {r['azienda']: r['segmento'] for r in csv.DictReader(open(ROOT + 'aziende-tutte.csv'), delimiter=';')}
state = {r['azienda']: r['stato'].split()[0] for r in csv.DictReader(open(CENSUS), delimiter=';')}
gone = {r[0] for r in rows('gone.txt')} | {a for a, s in state.items() if s in ('acquisita', 'chiusa', 'licenza')}
ai = [r for r in csv.DictReader(open(ROOT + 'gruppi-per-azienda.csv'), delimiter=';') if r['ia'] == 's' and r['zona'] == 'fuori']
free = [r for r in ai if r['azienda'] not in BIG | gone and segment[r['azienda']] != 'chip interno di big tech']
small = [r for r in free if segment[r['azienda']] in ('edge/embedded', 'IP')]
print(f'ai={len(ai)} independent={len(free)} small_chips={len(small)}')
for name, group in (('independent', free), ('small_chips', small)):
    known = sum(r['gruppo'] != 'D1' for r in group)
    hardware = sum('1' in (r['emulatore'], r['fpga']) for r in group)
    simulator = sum('1' in (r['uvm'], r['sim_comm']) for r in group)
    paid = sum(r['sim_comm'] == '1' for r in group)
    print(f'{name}: with_source={known} emulator_or_fpga={hardware} uvm_or_paid_simulator={simulator} paid_simulator_by_name={paid}')

print('3. money')
rest = 100 - v['proto_first']
print(f'prototyping not_first_M={v["proto_market"] * rest / 100:.0f} second_M={v["proto_market"] * v["proto_second"] / 100:.1f}')
sim = v['sim_quarter'] * 4
print(f'simulation_year_M={sim:.0f} not_first_two_M={sim * (100 - v["sim_two_high"]) / 100:.0f}-{sim * (100 - v["sim_two_low"]) / 100:.0f}')
year = v['price'] * v['hours'] * (1 - v['aws_fee'])
print(f'one_machine_year={year:.0f}')
print(f'if_all_small_rent_M={len(small) * year / 1e6:.1f} if_all_small_buy_the_box_M={len(small) * v["box_price"] / 1e6:.1f}')
print(f'box_hours eight={v["box_price"] / v["f2_eight"]:.0f} one={v["box_price"] / v["f2_one"]:.0f}')

print('4. days from zero')
print('first_version={:.0f}-{:.0f}'.format(*(sum(v[f'{k}_{end}'] for k in ('days', 'host', 'cloud')) for end in ('low', 'high'))))
