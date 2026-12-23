# Riporti spezzati nei calendari pubblicati della corsia (23/12/2026)

Risultato: `docs/rtl-fpga/riporti-corsia/RISULTATI.md`. Nessun file di altri cambia: i programmi di `corsia-calendario/` si usano da fuori.

- `conta_riporti.py`: rifà una corsa pubblicata e conta i riporti spezzati in ogni suo calendario; `corri.sh`: le 14 corse e il confronto con `conta.sh`.
- `conta.sh`: secondo conto, in awk, sulle istruzioni e i core scritti da `conta_riporti.py` (indipendente nel conto, non nei dati).
- `conta_primo.py`: il conto veloce sul primo calendario ("A lista"), anche per i chip grandi; `risultati/primo.txt`, con il secondo conto in awk sulla destra.
- `rimisura.py` e `rimisura.sh`: i tre Rocket rifatti nella forma scelta con le catene intere (`risultati/rimisura/`, `docs/rtl-fpga/riporti-corsia/RIMISURA.md`); `frequenza.sh`: i µs con quei numeri.
- `b2.sh`: dove il piano B 2 pubblicato è lo stesso calendario del B 1 (`risultati/b2.txt`), quindi vale il conto di `conta_primo.py`.
- `prova_k4.py`: il PicoRV32 k 4 rifatto con le catene intere (`risultati/prova-k4.txt`).
- `prova_conto.py PEZZI VECCHIO.pkl NUOVO.pkl TSV`: il conto su un caso noto e su guasti messi apposta. PEZZI = i pezzi di lr10 senza stato morto (`o8-memorie/esegui.sh`, passo 6b); i due calendari sono `p5-k315-N4-s1.pkl` di
  `corsia-lr10/corsia_lr10.py --disegno`: NUOVO con il codice di oggi (sha256 cbd5de0d...); VECCHIO è del
  codice di prima della correzione, mai messo in un commit (5fe5fa7b...): non si rifà, la copia è nei file del progetto, `riporti-corsia/lr10-p5-vecchio.pkl`.
- `prova_esegui.py`: il ciclo del chip contro l'interprete di riferimento.
- `trova_danno.py`: cerca cicli in cui i riporti spezzati cambiano davvero il risultato, con stati a caso più estremi (`risultati/trova-danno-m1-k4.txt`: 20.000 cicli, circa 7 minuti con 4 processi attivi).

## I chip

Devono avere le impronte dei `.json` pubblicati (i programmi si fermano se no). Il convertitore di oggi rifiuta i Rocket (regola Q5), quindi si usa quello di allora:

```
C=$(mktemp -d); git archive 670f5008 lab/rtl-fpga | tar -x -C "$C"; . /home/claude/strumenti/ambiente.sh
R="$C/lab/rtl-fpga/luce-giro4/rocket/prepara_rocket.sh"
bash "$R" SmallRocket1CoreBusConfig /tmp/sr1       # Rocket piccolo, sha256 c85b82ce...
bash "$R" BigRocket1CoreBusConfig /tmp/br1         # Rocket grande, 7063d854...
bash "$R" BigRocket3x3CoreMeshConfig /tmp/br6      # Rocket a 6 core, 8a42bc60...
for n in 1 16; do                                  # PicoRV32: 5bacdd29... e 8e43b67f...
mkdir -p /tmp/multi$n; python3 -I "$C/lab/rtl-fpga/luce-giro3/lotti/multi_pico.py" $n > /tmp/multi$n/multi.v
python3 -I - "$C" $n <<'P'
import sys
sys.path.insert(0, sys.argv[1] + '/lab/rtl-fpga/fase1/fnxir')
import converti
t, _ = converti.mlir_da_verilog(['/home/claude/strumenti/src-picorv32/picorv32.v', f'/tmp/multi{sys.argv[2]}/multi.v'], 'multi_pico')
open(f'/tmp/multi{sys.argv[2]}/multi.fnx', 'w').write(converti.converti_testo(t, 'verilog')[0].testo())
P
done
```
