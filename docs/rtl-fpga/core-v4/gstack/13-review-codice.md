# Codice del core v4, giro 2: gstack `review` (22/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 1 MEDIO, 3 BASSI. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, fatta da
un'istanza di Claude separata su tutto `lab/rtl-fpga/core-v4/` a `e8f31180`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: letto tutto; RTL contro modello in tre misure mai provate (1 × 5 con L 16, 5 × 1 con L 5 e XF 1.024, 2 × 2 con L 3): 304 + 445 +
  601 casi, 0 errori; PicoRV32 1.500 Vcycle e Rocket 60, uguali all'interprete; i reset uno a uno.
- NON verificato: Vivado, frequenza, area; `prove4.py` e `guasti4.py` interi; i firmware completi.
- **Nessun errore di calcolo nel core con le misure di partenza.**

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 ALTO | `prove_modello.py` si ferma sempre: "maschera in un programma senza fermata" (seme denso 24, nato con la correzione del giro 1). Con una riga corretta: 144 + 75 programmi uguali | corretto; la corsa intera è nei risultati |
| M1 MEDIO | tre famiglie di guasti che nessuna delle 153 prove vede: V[a] a 6 bit; N a 8 bit con tabelle corte; fine del periodo e ultimo passo della raccolta insieme. L'RTL vero è giusto in tutti e tre | prove nuove `limite_indice`, `limite_tabelle`, `limite_corsa`, `limite_coda`, e 6 guasti nuovi in `guasti4.py` |
| B1 | CN = 9, XF = 300, DT = 0 si costruiscono: i primi due sbagliano senza errore | rifiutati dal caricatore e dalla costruzione dell'RTL |
| B2 | la maschera `SENZA_MEM` nel banco è un `int`: sopra 31 core guarda il bit sbagliato | maschera intera |
| B3 | `h_scrive` usato prima della dichiarazione: un lettore SystemVerilog severo (slang) rifiuta il core | dichiarazione spostata |

Rilievi del giro 1: corretti tutti tranne "densi contro Python" (A1) e, in parte, i sei guasti (M1).
