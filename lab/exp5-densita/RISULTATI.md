# C0: densità per server con RAM e CPU insieme (calcolo, stima)

Programmi: `densita.py` (valore atteso su una griglia di quantili) e `densita.awk` (estrazione casuale, metodo indipendente). Le due uscite coincidono: al massimo 1 sandbox di differenza e 0,01x.

Cosa si conta e le ipotesi sono scritte in testa a `densita.py`:
- dati RAM e CPU dalla prova 1;
- server da 8 vCPU e 30 GiB;
- quota di attesa da Ambar;
- preavviso perfetto per tutti.

## Risultato

- **Attese del modello (secondi)**: il nostro metodo R perde sempre. Riaccendere costa 4,1 s di CPU per risveglio, contro 0,6-1,4 s dello swap, quindi la CPU finisce prima della RAM. Con u = 0,05 core: R 0,28x, swap pigro di Kubernetes 1,61x.
- **Attese di 1 minuto**: lo swap vince (3,84x contro 1,39x).
- **Attese di 10 minuti (utente via) con poca CPU in lavoro**: R vince, 6,04x contro 4,11x dello swap pigro, cioè +47% di sandbox per server. Il ritardo di 0,8 s al ritorno dopo minuti è trascurabile.
- Con più CPU in lavoro (u = 0,2 o 0,5) il vantaggio sparisce: il modello è grezzo, perché la fase di lavoro cresce con l'attesa.

## Limiti (dichiarati)

- La CPU di S nella prova 1 include la rilettura fatta in Python (lenta): S è penalizzato, e un prodotto vero sarebbe più leggero. Questo rafforza la conclusione "R perde sulle attese brevi".
- La RAM di S su 10 minuti è estrapolata da 12 s: se il dev server ritocca altre pagine nel tempo, S peggiora. Non misurato.
- Nessuna prova con più sandbox insieme.

## Conseguenza

L'unico regime dove il nostro metodo può valere soldi è quello in cui l'utente si allontana per minuti, prima che la piattaforma spenga la sandbox per inattività. È il caso delle sandbox interattive: Ambar misura 66-90% del tempo in attesa dell'utente. Prossimo passo: misurarlo (attese lunghe, RAM di S nel tempo).
