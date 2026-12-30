# Registro unico dei brevetti
Aggiornato il 30/12/2026. Non è un parere legale. Privato: non va nel repository, che è pubblico.

## Stato in una riga
**157 brevetti: 157 letti per intero sull'originale, 0 letto tranne le pagine standard finali, 0 solo nelle rivendicazioni, 0 non ancora letti.** Quelli "letti" sono letti: non vanno rifatti da capo.

## Dove stanno le cose
- **Il verdetto di ogni idea, con le frasi copiate dagli originali:** `verdetti/VERDETTI.md`. È il documento da aprire per primo.
- **Le regole in un elenco solo, R1-R44:** in fondo a `verdetti/VERDETTI.md`.
- **L'idea del posto preparato prima:** `confronti/POSTO-PRONTO.md`. **Ripartire sui computer, correre sulle FPGA:** `confronti/COMPUTER-E-FPGA.md`.
- **I due testi vecchi che non sono in elenco ma servono alle difese:** `originali/difesa/`.
- **Che cosa dice ogni brevetto, uno per uno:** `note/appunti-lettura.md`.
- **Gli originali:** `originali/` (PDF) e `originali/testi/` (testo). Per i vecchi brevetti che erano solo immagini, `originali/testi-ocr/`.

## Le parole che si usano qui
- **Letto** = scaricato il documento originale e letto tutto, comprese le rivendicazioni (le parti che contano per legge). Il testo giapponese è letto nella traduzione automatica.
- **Buttata** = ogni passo di almeno una rivendicazione indipendente di un brevetto vivo c'è nella nostra idea.
- **Tenuta** = in ogni rivendicazione indipendente letta manca almeno un passo.
- **Coperta alla lettera, tenuta solo sulla difesa** = i passi ci sono tutti, ma un testo più vecchio li descriveva già. È una difesa, non un permesso.
- **In sospeso** = non ancora letto. Mai scrivere "debole".
- **Chiuso** = il passo è sparito dal disegno, oppure il brevetto risulta morto sul registro ufficiale, oppure lo scrive un avvocato di brevetti.

## Le idee, una per riga
| Idea | Verdetto |
| --- | --- |
| **Motore v4 e corsia** (il motore scritto oggi) | coperto alla lettera da US 8516454, US 9954530, US 9276572 e, con memorie a più porte, US 7930666; tenuto solo sulla difesa: niente FPGA vera, niente clienti |
| A. Circuiti uguali usati a turno | buttata |
| B. Pezzo cambiato in software accanto al circuito pronto (anche il lavoro pezzo-cambiato) | buttata; la forma vicina B è coperta alla lettera da US 8516454 e tenuta solo sulla difesa |
| C. Partire dal programma e passare al circuito | buttata |
| D. Registrare la prova prima, o indovinare e correggere | non più bloccata: tutti i brevetti che la coprivano sono scaduti |
| E. Le 5 forme di debug buttate | buttate |
| F. Debug scelto: stato salvato e tratto rifatto su processori normali | tenuta, con scorciatoie da spegnere e punti aperti |
| G. Saltare le parti ferme o riusare risultati gia' calcolati | buttata su più processori; su uno solo si può riaprire se la scadenza di US 7979820 è confermata |
| H. Moltiplicatori sulla GPU | una forma tenuta con quattro punti aperti, due buttate |
| I. Tutto caricato come programma su processori uguali (ripartenza) | coperta alla lettera da US 8516454 e US 9276572, tenuta solo sulla difesa |
| J. Rifare solo la parte cambiata del programma | tenuta |
| K. Direttore veloce (famiglia Tabula, oggi Altera) | come I, coperta alla lettera da US 8516454 e US 9276572, tenuta solo sulla difesa |
| L. Prima i tempi poi i dati, e copia della rete in ogni FPGA | tenuta; la copia piccola è un punto aperto |
| M. Mandare solo i valori cambiati fra FPGA | coperta alla lettera da US 10127339, tenuta solo sulla difesa |
| N. Dividere il banco UVM in automatico | tenuta, con un punto aperto |
| O. Trovare da soli la modifica che rompe il test; riusare la fotografia del chip | tenuta, con un punto aperto |
| P. Memoria in comune fra server (progetto vecchio, prima delle FPGA) | fuori da Fenvix, non si costruisce |
| R. Seconda luce (il chip di riferimento accanto a quello in prova) | qui solo le letture; il verdetto è nel lavoro sulla seconda luce |

## Un verdetto per esteso, tenuto qui

### US 11,221,864 B1, Synopsys: circuiti uguali usati a turno. **L'idea resta buttata, e adesso il motivo è solido.**
- Letto il 30/12/2026: tutte le 24 pagine del documento (testo e 20 rivendicazioni; delle figure ho letto le descrizioni). `originali/US11221864.pdf`.
- Domanda del 29/5/2020, prima data 3/6/2019, concesso l'11/1/2022, 33 giorni aggiunti: 20 anni fino al **1/7/2040** (CALCOLATO). **Non verificato** se le tasse sono pagate.
- Rivendicazioni indipendenti: 1 (sistema), 8 (metodo), 15 (ambiente). Chiedono le stesse cose:

| Passo chiesto dalla rivendicazione 1 | Nella nostra idea |
| --- | --- |
| "analyze the electronic circuit design for a plurality of electronic circuits that are repetitive" | **c'è:** si cercano le celle uguali della matrice |
| "partition the plurality of electronic circuits onto a single partition" | **c'è:** 64 celle in un gruppo solo |
| "map the single partition onto a single programmable logic element (PLE)" | **c'è:** la descrizione dice che questo elemento può essere anche una FPGA intera |
| "configure the reprogrammable hardware emulation system to emulate the plurality of electronic circuits using the single PLE" | **c'è** |

- Usare i circuiti "a turno" non è nemmeno richiesto dalla 1: compare nelle rivendicazioni 5, 12 e 18 ("sequentially provide"). Quindi cambiare il modo di fare i turni **non** ci fa uscire.
- **Che cosa ne sta fuori, nella mia lettura:** un compilatore che non cerca mai i pezzi uguali. Il motore v4 dà tutte le operazioni a processori programmabili: in una ricerca per parola nel codice sul ramo `claude/agenti` non ho trovato un passo che cerchi copie uguali. Non è una lettura completa del codice. **Regola: non aggiungerlo.**
- **Punto aperto, non usato per il verdetto:** la rivendicazione è molto larga, e circuiti uguali a turno su FPGA potrebbero essere stati pubblicati prima del 2019. Se è così il brevetto si potrebbe contestare. Prova non cercata qui; finché nessuno lo annulla, vale.
- gstack e revisori esterni hanno controllato questo verdetto: confermato.

## Elenco completo
"Vivo o scaduto" viene dalla pagina Google del brevetto, oppure dal calcolo sulla copertina dove "(Google)" non c'è. Le tasse sul registro ufficiale americano non sono state controllate.

### A. Circuiti uguali usati a turno
Buttata.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 11221864 | **sì** | vivo fino al 1/7/2040 (Google) | chip-enorme/RISULTATI.md<br>chip-enorme/gstack/RISULTATI-giro2.md |

### B. Pezzo cambiato in software accanto al circuito pronto (anche il lavoro pezzo-cambiato)
Buttata; la forma vicina B è coperta alla lettera da US 8516454 e tenuta solo sulla difesa.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 12321675 | **sì** | vivo fino al 25/11/2043 (Google) | DETTAGLI.md<br>direzione-chip-ai/DETTAGLI.md |

### C. Partire dal programma e passare al circuito
Buttata.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 10885247 | **sì** | vivo fino al 5/4/2039 (Google) | ripartenza/RISULTATI.md<br>ripartenza/brevetti/BREVETTI.md |
| US 11003471 | **sì** | scaduto per tasse non pagate (Google) | ripartenza/brevetti/BREVETTI.md |
| US 10990730 | **sì** | scaduto per tasse non pagate (Google) | ripartenza/brevetti/BREVETTI.md |
| US 10997338 | **sì** | scaduto per tasse non pagate (Google) | ripartenza/brevetti/BREVETTI.md |
| US 11853668 | **sì** | vivo fino al 18/10/2041 (Google) | docs/rtl-fpga/luce-giro4/RISULTATO.md<br>ripartenza/RISULTATI.md |

### D. Registrare la prova prima, o indovinare e correggere
Non più bloccata: tutti i brevetti che la coprivano sono scaduti.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 8781808 | **sì** | scaduto per tasse non pagate (Google) | chip-enorme/RISULTATI.md<br>chip-enorme/gstack/00-fatti.md |
| US 20130179142 | **sì** | domanda abbandonata (Google) | openevolve/prova-1/RISULTATI.md |
| US 8494831 | **sì** | scaduto per età | chip-enorme/RISULTATI.md<br>chip-enorme/gstack/RISULTATI-giro1.md |
| US 8855994 | **sì** | scaduto per età | chip-enorme/RISULTATI.md<br>chip-enorme/gstack/RISULTATI-giro1.md |
| US 12580682 | **sì** | vivo fino al 16/5/2042 (Google) | openevolve/prova-1/RISULTATI.md |
| US 6031987 | **sì** | scaduto per età | openevolve/prova-1/RISULTATI.md |
| US 6341262 | **sì** | scaduto per età | openevolve/prova-1/RISULTATI.md |
| US 7840397 | **sì** | scaduto per tasse non pagate (Google) | aggiunto durante la lettura |

### E. Le 5 forme di debug buttate
Buttate.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 9852244 | **sì** | vivo fino al 19/6/2035 (Google) | debug/brevetti/BREVETTI.md<br>debug/gstack/01-decisione.md |
| US 10331825 | **sì** | attivo, depositato il 6/9/2018, scadenza non indicata (Google) | debug/brevetti/BREVETTI.md<br>debug/gstack/01-decisione.md |
| US 11200149 | **sì** | vivo fino al 1/4/2039 (Google) | debug/brevetti/BREVETTI.md |
| US 11726899 | **sì** | attivo, depositato il 11/11/2021, scadenza non indicata (Google) | debug/brevetti/BREVETTI.md |
| US 12001317 | **sì** | attivo, depositato il 27/6/2023, scadenza non indicata (Google) | debug/brevetti/BREVETTI.md |
| US 7555424 | **sì** | vivo fino al 20/10/2027 | debug/brevetti/BREVETTI.md |
| US 7440884 | **sì** | scaduto per età | debug/brevetti/BREVETTI.md |
| US 10664637 | **sì** | vivo fino al 8/11/2038 (Google) | debug/brevetti/BREVETTI.md<br>debug/gstack/03-prossimo-passo.md |
| US 9183329 | **sì** | vivo fino al 12/9/2032 (Google) | debug/brevetti/BREVETTI.md<br>docs/rtl-fpga/verifica-fable/VERIFICA.md |

### F. Debug scelto: stato salvato e tratto rifatto su processori normali
Tenuta, con scorciatoie da spegnere e punti aperti.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 6061511 | **sì** | scaduto per età | debug/RISULTATI.md<br>debug/brevetti/BREVETTI.md |
| US 5822564 | **sì** | scaduto per età | debug/brevetti/BREVETTI.md<br>docs/rtl-fpga/debug-e-luce/ceo-review-innovazione.md |
| US 7480610 | **sì** | scaduto per età | debug/brevetti/BREVETTI.md |
| US 20080306721 | **sì** | domanda abbandonata secondo Google | debug/brevetti/BREVETTI.md |
| US 11537504 | **sì** | vivo fino al 28/1/2041 (Google) | debug/brevetti/BREVETTI.md |
| US 9767237 | **sì** | attivo, depositato il 13/11/2015, scadenza non indicata (Google) | debug/brevetti/BREVETTI.md |
| US 10503848 | **sì** | vivo fino al 29/7/2036 (Google) | debug/brevetti/BREVETTI.md |
| US 7707021 | **sì** | scaduto per tasse secondo Google (30/5/2022), da confermare | debug/brevetti/BREVETTI.md |
| US 7984400 | **sì** | vivo fino al 6/8/2029 | debug/brevetti/BREVETTI.md |
| EP2165280 | **sì** | in vigore fino al 9/5/2028, solo nei paesi europei dove è stato confermato | debug/brevetti/BREVETTI.md |
| US 10073932 | **sì** | vivo fino al 22/3/2037 (Google) | debug/brevetti/BREVETTI.md |
| US 12614011 | **sì** | vivo fino al 9/11/2044 (Google) | debug/brevetti/BREVETTI.md |
| US 12293139 | **sì** | vivo fino al 12/9/2043 (Google) | debug/brevetti/BREVETTI.md |
| US 7739093 | **sì** | vivo fino al 14/9/2028 | debug/brevetti/BREVETTI.md |
| US 8739090 | **sì** | vivo fino al 28/5/2033 | debug/brevetti/BREVETTI.md |
| US 10540466 | **sì** | vivo fino al 22/4/2038 (Google) | debug/brevetti/BREVETTI.md |
| US 20170176529 | **sì** | Granted (Google) | debug/brevetti/BREVETTI.md |
| US 20170083652 | **sì** | domanda abbandonata (Google) | debug/brevetti/BREVETTI.md |
| US 9589084 | **sì** | vivo fino al 7/11/2034 (Google) | posizionamento/DETTAGLI.md<br>posizionamento/gstack/02-revisore-esterno.md |
| US 10539614 | **sì** | scaduto per tasse non pagate (Google) | aggiunto durante la lettura |

### G. Saltare le parti ferme o riusare risultati gia' calcolati
Buttata su più processori; su uno solo si può riaprire se la scadenza di US 7979820 è confermata.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 8311781 | **sì** | scaduto per età | ripartenza/velocita/BREVETTI.md<br>ripartenza/velocita/RISULTATI.md |
| US 7979820 | **sì** | scaduto per tasse secondo Google (19/8/2019), da confermare | docs/rtl-fpga/debug-e-luce/office-hours-idee-luce.md<br>docs/rtl-fpga/idee-fable/REVISIONE.md |
| US 6321363 | **sì** | scaduto per età | docs/rtl-fpga/debug-e-luce/office-hours-idee-luce.md<br>docs/rtl-fpga/idee-fable/REVISIONE.md |
| US 8156457 | **sì** | vivo fino al 25/6/2030 | docs/rtl-fpga/idee-fable/LISTA-FABLE.md<br>docs/rtl-fpga/idee-fable/REVISIONE.md |
| US 20040068701 | **sì** | domanda del 2002, sorte non verificata | docs/rtl-fpga/idee-fable/REVISIONE.md |
| US 5307479 | **sì** | scaduto per età | docs/rtl-fpga/idee-fable/REVISIONE.md |
| US 9217774 | **sì** | attivo, depositato il 29/8/2014, scadenza non indicata (Google) | docs/rtl-fpga/debug-e-luce/ceo-review-innovazione.md |

### H. Moltiplicatori sulla GPU
Una forma tenuta con quattro punti aperti, due buttate.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 9128748 | **sì** | vivo fino al 29/4/2031 (Google) | chip-enorme/direttori/RISULTATI.md<br>chip-enorme/direttori/codice/DIRETTORI.md |
| US 9672065 | **sì** | scaduto per tasse non pagate (Google) | gpu/brevetti/BREVETTI.md<br>gpu/gstack/02-revisore-giro1.md |
| US 8516454 | **sì** | vivo fino al 15/6/2030 | gpu/brevetti/BREVETTI.md<br>gpu/gstack/06-revisore-giro5.md |
| US 9032377 | **sì** | vivo fino al 18/12/2029 (Google) | gpu/brevetti/BREVETTI.md |
| US 8751211 | **sì** | vivo fino al 16/12/2031 | gpu/brevetti/BREVETTI.md |
| US 9087166 | **sì** | attivo, depositato il 28/4/2014, scadenza non indicata (Google) | gpu/brevetti/BREVETTI.md |
| US 10509876 | **sì** | vivo fino al 6/11/2031 (Google) | gpu/brevetti/BREVETTI.md |
| US 9684494 | **sì** | scaduto per tasse non pagate (Google) | gpu/brevetti/BREVETTI.md |
| US 9684744 | **sì** | attivo, depositato il 15/10/2015, scadenza non indicata (Google) | gpu/brevetti/BREVETTI.md |
| US 9015026 | **sì** | vivo fino al 10/6/2032 (Google) | gpu/brevetti/BREVETTI.md<br>piccole-modifiche/DIFETTO-CHIP-AI.md |
| US 8738349 | **sì** | scaduto per tasse secondo Google (29/6/2026), da confermare | gpu/brevetti/BREVETTI.md<br>scambio-ricerca-28-12/DETTAGLI.md |
| US 12517743 | **sì** | vivo fino al 1/4/2044 (Google) | gpu/brevetti/BREVETTI.md |

### I. Tutto caricato come programma su processori uguali (ripartenza)
Coperta alla lettera da US 8516454 e US 9276572, tenuta solo sulla difesa.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 8612201 | **sì** | vivo fino al 19/9/2029 | piccole-modifiche/DIFETTO-CHIP-AI.md<br>ripartenza/RISULTATI.md |
| US 9910810 | **sì** | vivo fino al 16/5/2036 (Google) | ripartenza/RISULTATI.md<br>ripartenza/brevetti/BREVETTI.md |
| US 9171111 | **sì** | scaduto per tasse non pagate (Google) | ripartenza/brevetti/BREVETTI.md |
| US 7509602 | **sì** | scaduto per età | ripartenza/brevetti/BREVETTI.md |
| US 5551013 | **sì** | scaduto per età | docs/rtl-fpga/verifica-fable/VERIFICA.md<br>docs/rtl-fpga/verifica-fable/verdetto-fable.md |
| US 6618698 | **sì** | scaduto per età | ripartenza/brevetti/BREVETTI.md |
| US 7047179 | **sì** | scaduto per età | ripartenza/brevetti/BREVETTI.md<br>ripartenza/velocita/BREVETTI.md |
| US 7260794 | **sì** | scaduto per età | ripartenza/velocita/BREVETTI.md<br>ripartenza/velocita/RISULTATI.md |
| US 11520531 | **sì** | attivo, depositato il 31/12/2020, scadenza non indicata (Google) | DETTAGLI.md<br>ripartenza/brevetti/BREVETTI.md |
| US 10534625 | **sì** | vivo fino al 13/8/2037 (Google) | piccole-modifiche/DIFETTO-CHIP-AI.md<br>piccole-modifiche/gstack/09-difetto-rilettura.md |
| US 10860763 | **sì** | vivo fino al 21/11/2037 (Google) | ripartenza/brevetti/BREVETTI.md |
| US 11763053 | **sì** | vivo fino al 9/6/2041 (Google) | ripartenza/brevetti/BREVETTI.md |
| US 11194943 | **sì** | vivo fino al 27/12/2039 (Google) | ripartenza/brevetti/BREVETTI.md |
| US 10949588 | **sì** | vivo fino al 17/3/2038 (Google) | ripartenza/brevetti/BREVETTI.md |

### J. Rifare solo la parte cambiata del programma
Tenuta.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 5586328 | **sì** | scaduto per età | ripartenza/brevetti/BREVETTI.md |
| US 8666721 | **sì** | vivo fino a circa il 27/2/2028 | ripartenza/brevetti/BREVETTI.md |
| US 11003819 | **sì** | attivo, depositato il 13/9/2019, scadenza non indicata (Google) | ripartenza/brevetti/BREVETTI.md |
| US 12632628 | **sì** | attivo, depositato il 25/2/2025, scadenza non indicata (Google) | ripartenza/brevetti/BREVETTI.md |
| US 20120180011 | **sì** | domanda pubblicata, sorte non verificata | ripartenza/brevetti/BREVETTI.md |

### K. Direttore veloce (famiglia Tabula, oggi Altera)
Come I, coperta alla lettera da US 8516454 e US 9276572, tenuta solo sulla difesa.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 9954530 | **sì** | vivo fino al 16/6/2033 (Google) | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 8788987 | **sì** | scaduto per tasse non pagate (Google) | ripartenza/velocita/TABULA.md<br>ripartenza/velocita/gstack/03-brevetti-tabula.md |
| US 20040123258 | **sì** | domanda del brevetto US 7260794, scaduto | ripartenza/velocita/TABULA.md |
| US 9000801 | **sì** | vivo fino al 6/6/2033 (Google) | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 9203397 | **sì** | attivo, depositato il 15/12/2012, scadenza non indicata (Google) | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 10354706 | **sì** | vivo fino al 3/5/2033 (Google) | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 8456190 | **sì** | scaduto per tasse secondo Google (7/7/2025), da confermare | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 8674721 | **sì** | vivo fino all'11/2/2029 | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 8928352 | **sì** | vivo fino all'11/2/2029 | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 8650514 | **sì** | trattato come vivo fino al 6/4/2031 | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 9257986 | **sì** | scaduto per tasse non pagate (Google) | ripartenza/velocita/TABULA.md |
| US 8806404 | **sì** | vivo fino al 24/11/2030 | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 9183344 | **sì** | scaduto per tasse non pagate (Google) | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 9659124 | **sì** | scaduto per tasse non pagate (Google) | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 8138789 | **sì** | vivo fino all'8/9/2028 | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 8598907 | **sì** | vivo fino all'8/9/2028 | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 7825685 | **sì** | risulta scaduto per tasse, da confermare | ripartenza/velocita/TABULA.md |
| US 7797497 | **sì** | scaduto per tasse secondo Google (22/10/2018), da confermare | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 8230182 | **sì** | scaduto per età | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 7872496 | **sì** | scaduto per età | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 8193830 | **sì** | scaduto per età | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 8305110 | **sì** | scaduto per età | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 9041430 | **sì** | scaduto per tasse non pagate (Google) | ripartenza/velocita/TABULA.md<br>scadenze.txt |
| US 7317331 | **sì** | scaduto per età | scadenze.txt |
| US 7656188 | **sì** | scaduto per età | scadenze.txt |
| US 8183882 | **sì** | scaduto per età | scadenze.txt |
| US 7587698 | **sì** | scaduto per età | scadenze.txt |
| US 8664974 | **sì** | scaduto per età | scadenze.txt |
| US 8683410 | **sì** | scaduto per età | scadenze.txt |
| US 7825687 | **sì** | scaduto per età | scadenze.txt |
| US 7930666 | **sì** | vivo fino a circa il 9/2/2029 | scadenze.txt |
| US 8434045 | **sì** | scaduto per età | scadenze.txt |
| US 9385725 | **sì** | scaduto per età (Google) | scadenze.txt |
| US 8093922 | **sì** | vivo fino al 27/5/2027 | scadenze.txt |
| US 9490814 | **sì** | scaduto per tasse non pagate (Google) | scadenze.txt |
| US 9276572 | **sì** | attivo, depositato il 19/1/2015, scadenza non indicata (Google) | scadenze.txt |
| US 8941409 | **sì** | vivo fino al 24/10/2032 | scadenze.txt |
| US 9148151 | **sì** | vivo fino al 18/4/2033 (Google) | scadenze.txt |

### L. Prima i tempi poi i dati, e copia della rete in ogni FPGA
Tenuta; la copia piccola è un punto aperto.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 12093752 | **sì** | vivo fino al 4/2/2043 (Google) | chip-enorme/RISULTATI.md<br>chip-enorme/direttori/BOZZA.md |
| US 12405842 | **sì** | vivo fino al 29/1/2044 (Google) | chip-enorme/direttori/BOZZA.md<br>chip-enorme/direttori/RISULTATI.md |
| US 5801938 | **sì** | scaduto per età | chip-enorme/direttori/BOZZA.md<br>chip-enorme/direttori/RISULTATI.md |
| US 8640070 | **sì** | scaduto per tasse non pagate (Google) | chip-enorme/direttori/BOZZA.md<br>chip-enorme/direttori/RISULTATI.md |
| US 9002693 | **sì** | vivo fino al 22/1/2033 (Google) | chip-enorme/direttori/BOZZA.md<br>chip-enorme/direttori/RISULTATI.md |
| US 11475199 | **sì** | attivo, depositato il 27/9/2021, scadenza non indicata (Google) | chip-enorme/direttori/BOZZA.md<br>chip-enorme/direttori/RISULTATI.md |
| US 7213216 | **sì** | scaduto per età (Google) | aggiunto durante la lettura |
| US 9400860 | **sì** | attivo, depositato il 24/5/2013, scadenza non indicata (Google) | aggiunto durante la lettura |
| US 9817934 | **sì** | attivo, depositato il 26/7/2016, scadenza non indicata (Google) | aggiunto durante la lettura |
| US 7665046 | **sì** | scaduto per età (Google) | aggiunto durante la lettura |
| US 9378321 | **sì** | scaduto per tasse non pagate (Google) | aggiunto durante la lettura |
| US 12730949 | **sì** | vivo fino al 6/7/2045 (Google) | aggiunto durante la lettura |
| US 20230060111 | **sì** | domanda abbandonata (Google) | aggiunto durante la lettura |
| US 7398445 | **sì** | scaduto per età (Google) | aggiunto durante la lettura |
| US 8392859 | **sì** | scaduto per età (Google) | aggiunto durante la lettura |
| US 6567962 | **sì** | scaduto per età (Google) | aggiunto durante la lettura |
| US 10796048 | **sì** | attivo, depositato il 15/6/2018, scadenza non indicata (Google) | aggiunto durante la lettura |
| JP5039698 | **sì** | scaduto per età (Google) | aggiunto durante la lettura |
| US 8935640 | **sì** | attivo, depositato il 17/4/2013, scadenza non indicata (Google) | aggiunto durante la lettura |
| US 6904576 | **sì** | scaduto per età (Google) | aggiunto durante la lettura |

### M. Mandare solo i valori cambiati fra FPGA
Coperta alla lettera da US 10127339, tenuta solo sulla difesa.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 7512728 | **sì** | scaduto per età | docs/rtl-fpga/debug-e-luce/office-hours-idee-luce-giro2.md |
| US 10127339 | **sì** | attivo, depositato il 10/6/2016, scadenza non indicata (Google) | docs/rtl-fpga/debug-e-luce/office-hours-idee-luce-giro2.md |

### N. Dividere il banco UVM in automatico
Tenuta, con un punto aperto.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 10719644 | **sì** | vivo fino al 29/7/2038 (Google) | piccole-modifiche/DETTAGLI.md<br>ripartenza/brevetti/BREVETTI.md |
| US 7257802 | **sì** | scaduto per età | piccole-modifiche/DETTAGLI.md<br>piccole-modifiche/gstack/03-revisore-esterno.md |
| US 9529963 | **sì** | scaduto per tasse non pagate (Google) | piccole-modifiche/gstack/01-plan-ceo-review.md |
| US 8327304 | **sì** | vivo fino al 30/12/2030 | piccole-modifiche/gstack/01-plan-ceo-review.md |

### O. Trovare da soli la modifica che rompe il test; riusare la fotografia del chip
Tenuta, con un punto aperto.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 9032371 | **sì** | vivo fino al 8/7/2032 (Google) | docs/rtl-fpga/oltre-velocita/RISULTATO.md |
| US 10509693 | **sì** | attivo, depositato il 4/3/2015, scadenza non indicata (Google) | docs/rtl-fpga/oltre-velocita/RISULTATO.md |
| US 11719749 | **sì** | vivo fino al 19/6/2041 (Google) | docs/rtl-fpga/oltre-velocita/RISULTATO.md |

### P. Memoria in comune fra server (progetto vecchio, prima delle FPGA)
Fuori da Fenvix, non si costruisce.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 10372335 | **sì** | attivo, depositato il 3/2/2017, scadenza non indicata (Google) | docs/mappa-repo/22-altri-rami3.md<br>docs/mappa-repo/24-altri-rami5.md |
| US 11379131 | **sì** | attivo, depositato il 26/4/2019, scadenza non indicata (Google) | docs/mappa-repo/24-altri-rami5.md<br>docs/mappa-repo/fonti-altri-rami.md |
| US 20170147227 | **sì** | Granted (Google) |  |

### R. Seconda luce (il chip di riferimento accanto a quello in prova)
Qui solo le letture; il verdetto è nel lavoro sulla seconda luce.

| Brevetto | Letto per intero | Vivo o scaduto | Dove se ne parla |
| --- | --- | --- | --- |
| US 9053264 | **sì** | vivo fino al 10/8/2033 (Google) | aggiunto durante la lettura |
| US 10949591 | **sì** | attivo, depositato il 20/11/2019, scadenza non indicata (Google) | aggiunto durante la lettura |
| US 10970443 | **sì** | attivo, depositato il 20/11/2019, scadenza non indicata (Google) | aggiunto durante la lettura |
| US 10936776 | **sì** | attivo, depositato il 30/3/2020, scadenza non indicata (Google) | aggiunto durante la lettura |
| US 9098652 | **sì** | vivo fino al 28/12/2033 (Google) | aggiunto durante la lettura |

## Che cosa NON c'è
- US 2024/0378175 e US 2024/0419516 (Etched): usati come notizie sul loro chip, non toccano una nostra idea.
- I circa cento brevetti Tabula che un lavoro precedente ha messo da parte dal solo titolo.
- I brevetti che nessuno di noi ha ancora trovato. Leggere tutto quello che conosciamo non prova che non ce ne siano altri.
- Un controllo delle tasse sul registro ufficiale. Da confermare o senza scadenza indicata: US 10331825, US 11726899, US 12001317, US 9767237, US 7707021, US 7979820, US 20040068701, US 9217774, US 9087166, US 9684744, US 8738349, US 11520531, US 11003819, US 12632628, US 20120180011, US 9203397, US 8456190, US 7825685, US 7797497, US 9276572, US 11475199, US 10127339, US 10509693, US 10372335, US 11379131, US 9400860, US 9817934, US 10796048, US 8935640, US 10949591, US 10970443, US 10936776.
