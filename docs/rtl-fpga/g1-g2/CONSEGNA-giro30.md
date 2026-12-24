# Consegna G1-G2, giro 30 (24/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- Verificato (MISURATO): i 4 rilievi del giro 30 (rapporti `gstack/61-review-giro30.md` e `gstack/62-revisore-esterno-giro30.md`) corretti in `lab/rtl-fpga/g1-g2/genera.py`, ognuno con il caso del revisore rifatto (righe uguali al chip o fermata); 33 casi dei revisori dei giri 29-30 come attesi (`lab/rtl-fpga/g1-g2/risultati/casi-revisori-giro30.txt`); prova a caso semi 400:499, 400 casi, 0 sbagliati (`risultati/fuzz-env-s400-499.txt`); PicoRV32 esito 0, stesso `.fnxm`; "rifatto da zero" del commit `5d13fb85` 8 su 8.
- NON verificato: `prova_vecchio.sh` intera con il `genera.py` finale (la macchina è stata spenta a metà dei casi, dopo che tutti i gusci erano stati generati). Il giro 31 di revisione non è fatto.

## A che punto sono
Il giro 30 **non è chiuso**. Correzioni scritte e provate come sopra; dettagli in `lab/rtl-fpga/g1-g2/RISULTATI.md` (paragrafo "Giro 30", riga 30 di "Revisioni", "Cosa cambia da fuori", tabella della prova a caso).

## Difetti aperti
- Nessun difetto grave aperto noto. Manca la prova: `prova_vecchio.sh` intera.
- Limite scritto (RISULTATI): un `bind` senza collegamenti in un sotto-modulo che ha due versioni elaborate con istanze diverse (la copia dell'albero non si fa): soluzione scritta, non fatta (nessun chip provato ha quella forma).
- Limite scritto dal giro 29 (BASSO): porta `enum` scritta come vettore nel guscio; soluzione scritta, da fare prima di G3.

## Prossimo passo (secondo il piano del thread)
1. `prova_vecchio.sh` intera sul commit di questa consegna.
2. Giro 31: gstack `review` completa con `--all-specialists` (rapporto 63) e revisore esterno nuovo (rapporto 64); si ripete finché è pulito con soli BASSI.
3. Poi G3 e G4 (con P0 e P1), poi U3, U4, U5b.

## Comandi per ripartire
```
cd lab/rtl-fpga/g1-g2
bash prova_vecchio.sh /tmp/pv31          # esito 0 atteso, circa 50-70 minuti
bash prova_pico.sh /tmp/pico31           # esito 0 atteso, circa 20-30 minuti
/home/claude/strumenti/venv/bin/python -I fuzz_env.py --genera genera.py --work /tmp/fz8 --seeds 500:599 --variants 4 -j 2
bash rifai_g12.sh /tmp/r31               # tutte le prove da una cartella nuova
```
