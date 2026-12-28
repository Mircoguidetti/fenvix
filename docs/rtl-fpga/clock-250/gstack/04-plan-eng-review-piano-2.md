# gstack `plan-eng-review` (1.115.0.0) su `../PIANO-2.md`, 26/12/2026

Skill usata per intero, dai file di gstack. Le scelte ai punti di approvazione sono "decise da Claude, da rivedere".

## Che cosa può partire (regola 3)
**Tutti e due i lavori possono partire.** Sono gratis e reversibili, e stanno in due commit separati. Nessuna sintesi.
1. **Core diviso: sì.** Toglie i tre percorsi più lenti del core nella sintesi vera. Va fatto prima delle 32 prove lunghe, che dipendono dal circuito finale.
2. **Corsia dai comandi: sì.** Senza, la forma da 306 core si pagherebbe e sarebbe senza corsia. Il revisore l'ha provato: `prova_design.py` oggi non se ne accorge.

## Passo 0: serve tutto?
- **Si riusa:** il cammino di `FNX_STADI` (chiesto, scritto, riletto, contato), `core_beside`, le liste dei guasti. Nessun programma nuovo.
- **Più di 8 file:** sì, ma quasi tutti sono liste di guasti o file generati. Tagliare vorrebbe dire togliere un controllo prima o dopo il pagamento.
- **Forma scelta:** un testo solo con una costante, non due core. Il core a 3 e 4 stadi resta quello di oggi, e si dimostra con le reti uguali.

## Architettura, codice, prove, prestazioni
| Domanda | Risposta |
| --- | --- |
| Un errore della corsia può restare muto? | comando, file riletto, `prova_design.py`, conto nel circuito finito, `regola.py`, `afi_on_machine.sh`: ognuno con un guasto apposta |
| La divisione cambia un ciclo che la corsia vede? | no: `lane_v` esce ancora al ciclo t + L. Il revisore ha provato 252 programmi con la corsia, 0 errori |
| Un guasto del core può non trovare più la sua riga? | `tests/fault_texts.py` conta ogni riga di ogni lista, corsia compresa |
| Che cosa non vede nessuna prova? | il clock vero: lo dice solo Vivado |
| Tempo di macchina | le prove della corsa 10 ancora in coda si fermano quando il circuito finale è pronto: si rifanno su quello |

## Fuori dal lavoro
L'host che accetta i programmi con la corsia; `lv` in `fnx4_passo.sv`; i fili fra macchina e core; ogni sintesi.

## Esito
Piano approvato con le sette correzioni del revisore esterno (`05-revisore-esterno-piano-2.md`), tutte già nel piano. Decisioni aperte: nessuna.
