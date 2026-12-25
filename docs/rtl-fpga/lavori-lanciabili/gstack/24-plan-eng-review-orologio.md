# plan-eng-review: orologio innestato, lavori liberi (25/12/2026)

gstack 1.114.1.0, commit 225af3000430, skill `plan-eng-review`, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-25-12-orologio.md`, ramo comune al commit c09ba66b.

## Scope
Che cosa parte a 0 € con l'orologio nei file veri. Una prova in Verilator, nessuna spesa, nessun thread toccato.

## Architecture
- **QK si divide:** comandi AFI, freni e FPGA finte sono di `f2-exchange-prep`. Qui il resto. In copia adesso, perché l'innesto tocca `core-v4-shell/aws/`, che i 324 core stanno cambiando.
- **Alternativa scartata, aspettare che `f2-exchange-prep` chiuda:** è al giro 12 e cambia ancora i programmi registrati. Le registrazioni si rifanno con un comando: si perde poco, si guadagnano giorni.
- **Alternativa scartata, scrivere un caricatore nuovo:** le parole le calcola già `carica4.py`; scriverne uno raddoppia il codice da provare. Usare tutto il programma host non va: apre solo FPGA vere.
- **Alternativa scartata, fare l'AFI con la sintesi a 324 core:** risparmierebbe una sintesi, ma quella è una misura e legge i nomi dei pezzi, che la cifratura può nascondere. E ripetere corse a 324 core vorrebbe dire simularne almeno 648. Non provato, non escluso per il futuro.
- **Q1 separata dalla risposta di Mirco:** la risposta serve per spendere, non per preparare.

## Code quality
Riuso: `programs.py`, `record_replay.py`, `on_machine.sh`, `launch.sh`, `save_dcp.sh`, `clock_cores.py`, `prova_design.py`, `fase3a/`. Un solo posto per i comandi AWS: `fai_aws.py`.

## Tests
- Rischio trovato: `f2-exchange-prep` ripete su `cores_top`, con un orologio e fuori dal top vero. La prova 3 chiede il top vero con due orologi.
- Rischio trovato: cambiare forma ai programmi può far calare la copertura senza che nessuno lo dica. Prova 2.
- Rischio trovato: il controllo dell'orologio può non leggere i nomi in un circuito cifrato. Prova 6 e trappola 1.

## Performance
9 corse in coda su GitHub: i lavori nuovi stanno nel container, tranne i 301 guasti.

## NOT in scope
Lanciare, spendere, dare comandi a Mirco, scrivere ai thread in corso, D1, la sintesi a 324 core.

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| Vincolo dell'orologio non applicato in un circuito cifrato | prova 6, "nomi nascosti" |
| Orologio dei core perso, letture tutte a 1 | prova 3, registro 0x34 |
| Due thread preparano la stessa corsa breve | il coordinatore avvisa quello della tabella di marcia |
| Allarme provato prima di raccogliere i risultati | lavoro 2, prova 3 |
| 324 core e memorie innestati insieme | mai insieme, conferma del coordinatore |

## Esito
La decisione regge. Il revisore esterno (`25-revisore-esterno-orologio.md`) ha trovato 3 alti nei testi; le correzioni non sono state rilette, perché il lavoro è sospeso.
