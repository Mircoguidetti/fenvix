"""How fast our engine must be on OpenTitan for the customer rule of COSTO-CLIENTE.md, by number of FPGAs. ESTIMATES on customer_inputs.txt.

python3 -I threshold.py            Second way: threshold.sh, that runs customer_cost.awk with the prices of 8 FPGAs scaled down.
The two prices of 8 FPGAs (AWS and ours) are divided in proportion, as customer_cost.py does for one. Speeds of Verilator: RISULTATI-O1a.md, MEASURED."""
import contextlib
import importlib.util
import io
import os

here = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("customer_cost", os.path.join(here, "../obiettivo-uvm/customer_cost.py"))
c = importlib.util.module_from_spec(spec)
with contextlib.redirect_stdout(io.StringIO()): spec.loader.exec_module(c)
c.v["F2"] = float(next(line.split()[1] for line in open(os.path.join(here, "../obiettivo-uvm/customer_inputs.txt")) if line.split()[:1] == ["F2"]))      # customer_cost.py ends with the price of Frankfurt
VERILATOR = {"newest server": 24631, "oldest server": 10684}      # cycles/s, best median of each
CLOCK = 229.9e6      # trial synthesis of 2026-12-24, 64 cores


def engine(rule, bench, trip, speed):      # times Verilator that the engine alone must do: bench() of customer_cost.py turned round, packets that make the bench 4 times lighter
    left = (bench / 4 + 1 - bench) / rule - bench / 4 - trip * speed / 1e6 * (1 - bench)
    return (1 - bench) / left if left > 0 else None


for n in (1, 2, 4, 8):
    c.BOARDS["n"] = (c.v["F2"] + c.v["PRICE"]) * n / 8
    for hours in (2, 4, 8):
        k = c.rule(hours, "Verilator", "n"); text = f"{n} FPGAs, test of {hours} h with Verilator: rule {k:.2f}"
        for name, speed in VERILATOR.items(): text += f"; {name} {k * speed / 1000:.0f} kHz, {CLOCK / (k * speed):.0f} engine cycles without a bench"
        print(text)
        for bench in (.2, .5):
            for trip in (0, 2.5):
                e = engine(k, bench, trip, VERILATOR["newest server"])
                print(f"    bench {100 * bench:.0f} %, trip {trip} us, newest server: engine alone " + (f"{e:.2f} times, at most {CLOCK / e / VERILATOR['newest server']:.0f} engine cycles" if e else "impossible"))
for name, cycles in (("csrng_edn_concurrency", 20555994), ("otp_ctrl_mem_access", 3955438)):
    for server, speed in VERILATOR.items():
        print(f"{name}, {server}: {cycles / speed / 60:.1f} minutes with Verilator; our compilation alone {c.v['US'] / 60:.1f}")
for hours in (4, 8): print(f"a test of {hours} h on the newest server is {hours * 3600 * VERILATOR['newest server'] / 1e6:.0f} million cycles")
print(f"5.5 times: {5.5 * 24.631:.0f} and {5.5 * 10.684:.0f} kHz, {CLOCK / 5.5 / 24631:.0f} and {CLOCK / 5.5 / 10684:.0f} engine cycles at {CLOCK / 1e6} MHz")
c.v["CPU"] = 2.856 / 16; c.TODAY["Verilator"] = (c.v["CPU"], 0, c.v["VER"])      # Verilator on 2 cores, as measured, instead of 32
print("Verilator on a machine of 2 cores:", ", ".join(f"{n} FPGAs {h} h {c.rule(h, 'Verilator', c.BOARDS.setdefault(n, (c.v['F2'] + c.v['PRICE']) * n / 8) and n):.2f}" for n in (1, 2, 4, 8) for h in (4, 8)))
