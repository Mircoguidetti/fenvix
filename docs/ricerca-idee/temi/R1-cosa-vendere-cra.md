# R1 — Cosa vendere e a che prezzo: manutenzione del kernel per produttori soggetti al CRA

Ricercatore R1, giro 13, 13/12/2026. Candidato 2 del memo `docs/memos/ricerca-prodotto-14-12.md`.

## Cosa ha verificato / cosa NON ha verificato

- **ID letti per intero (50):** R1001, R1003 (indice usato come dato), R1004, R1007, R1008, R1011, R1012, R1013, R1014, R1015, R1016, R1017, R1018, R1019, R1021, R1022, R1023, R1024, R1028, R1030, R1031, R1032, R1033, R1034, R1040, R1042, R1043, R1044, R1045, R1047, R1048, R1049, R1050, R1051, R1052, R1053, R1054, R1056, R1059, R1060, R1061, R1063, R1064, R1065, R1066, R1068, R1071, R1072, R1073, R1075. Riletti per intero da schede vecchie: M4044, I5001 (artt. 13, 14, 64, 69, 71, Allegato I), K5041, K5058, M4067.
- **Doppie (scaricate, non contate):** R1009 e R1010 (= K5051), R1026 (= K5041), R1029 (= K5054), R1041 (= R1023), R1058 (= M4067).
- **Letta in parte:** R1069 (PDF PHYTEC, impaginazione illeggibile, nessun numero).
- **Bloccate o vuote (18):** R1002, R1005 (pagina prezzi Timesys 404), R1006, R1020, R1025, R1027, R1035, R1036, R1037, R1038, R1039 (DigiKey 403), R1046 (Linutronix 404), R1055, R1057, R1062, R1067, R1070, R1074 (lore, Anubis).
- **Ricerche WebSearch usate:** 23 su 40.
- **Calcoli (rifatti in due modi, uscite uguali):** `calcoli/R1_cra_stable.py` + `.awk` → `R1_cra_stable.out`, `R1_cra_stable_awk.out` (ChangeLog delle stable scaricati da kernel.org in `/tmp/r1_data/cl`, 53 MB, non nel repo); `calcoli/R1_cra_prezzi.py` + `.awk` → `R1_cra_prezzi.out`, `R1_cra_prezzi_awk.out`. Il nome `R1_vm_in_piu.*` già presente è del memo, non mio.
- **NON verificato (non esiste in pubblico dopo la ricerca):** ore reali di un merge di stable su un ramo BSP NXP; prezzi di Wind River, Digi, Lynx, Ubuntu Pro for Devices, Foundries.io, Torizon Enterprise; tasso di conflitti sul ramo NXP vero. Dettagli in fondo.
- **Revisione gstack + revisore esterno: NON fatta da questo ricercatore.** Va fatta dalla sessione principale.

## Cosa vendiamo e a chi (una riga)

Vendiamo il ramo kernel del fornitore di chip (BSP NXP/ST/TI) tenuto aggiornato con le stable e, dopo la fine della stable, con i backport, in modo che il produttore possa dire "nessuna vulnerabilità sfruttabile nota" e consegnare aggiornamenti di sicurezza per il periodo CRA; a produttori europei di dispositivi Linux embedded (PMI industriali, medicali, domotica) che oggi lo fanno a mano o non lo fanno. Ogni numero fuori da questa riga (OTA, cloud, distro server) si usa solo come riferimento di prezzo, non come mercato.

## (c) Il CRA sul testo (I5001, Reg. UE 2024/2847) — date e obblighi

- **Date certe** [fonte: I5001, art. 71(2)]: il regolamento si applica dall'11/12/2027; l'art. 14 (segnalazioni) dall'11/9/2026, il capo IV (organismi notificati) dall'11/6/2026. La pagina della Commissione aggiornata il 27/7/2026 conferma ancora l'11/12/2027 [fonte: R1061]. Il rinvio "omnibus" trovato riguarda l'AI Act, non il CRA [fonte: R1063]. Nessun rinvio del CRA trovato.
- **Prodotti già sul mercato** [fonte: I5001, art. 69(2)-(3)]: quelli immessi prima dell'11/12/2027 sono soggetti solo se modificati in modo sostanziale, **ma l'art. 14 vale anche per loro**. Quindi da settembre 2026 il produttore deve segnalare le vulnerabilità sfruttate anche su dispositivi vecchi, senza obbligo di correggerle per legge [deduzione dal testo].
- **Periodo di supporto** [fonte: I5001, art. 13(8)]: almeno 5 anni (meno solo se l'uso previsto è più breve); ogni aggiornamento di sicurezza resta disponibile almeno 10 anni [art. 13(9)].
- **Cosa chiede** [fonte: I5001, Allegato I, parte I(2)(a) e (c); parte II (1)-(8)]: immesso "senza vulnerabilità sfruttabili note"; vulnerabilità corrette "senza ritardo" con aggiornamenti di sicurezza, separati dalle funzioni quando possibile, gratuiti per l'utente. Art. 13(6): la correzione va condivisa con chi mantiene il componente.
- **Segnalazioni** [fonte: I5001, art. 14]: allerta 24 h, notifica 72 h, rapporto finale entro 14 giorni dalla correzione.
- **Sanzioni** [fonte: I5001, art. 64(2)-(4), (10)]: fino a 15 M€ o 2,5% del fatturato (Allegato I, artt. 13, 14); 10 M€/2%; 5 M€/1%. Micro e piccole imprese non hanno sanzioni per il solo ritardo dell'allerta 24 h.

**Conseguenza per cosa vendere [deduzione]:** il prodotto non è "un merge", è "il produttore può dimostrare per 5 anni che il kernel del dispositivo non ha CVE note non corrette". Le stable unite al ramo BSP sono il modo più economico di farlo finché la stable vive (6.6 fino a 12/2027, 6.12 più a lungo) [fonte: O3005 citata in O3; R1040: "Attempts to filter out only the changes you run results in a kernel tree that is impossible to merge correctly with future upstream releases"].

## (a) Quanto costano oggi le alternative

| Alternativa | Prezzo pubblico | Cosa copre | Fonte |
|---|---|---|---|
| Timesys (NXP), manutenzione BSP | 75.000 $ per 3 schede/anno (2020) = 23.105 €/scheda | rebase "NXP patches (5000+)", 2 release/anno, 1 urgenza | M4044 |
| Fai da te (stima Timesys/NXP) | 90.000 $ 1 scheda; 150.000 $ 3; 215.000 $ 5 | stesso lavoro, interno | M4044 (cifra del venditore) |
| CIP (Linux Foundation) | Silver 5.000 $ (<1.000 dip.) + LF Silver 5.000 $ (<100 dip.) = 9.242 € | kernel SLTS 6.1/6.12 fino a 2033/2035, **senza patch NXP** | R1065 (statuto 9/3/2026), R1030 |
| CIP, scheda di riferimento | 20.000 $/scheda/anno (pagina 2022) | scheda testata in CIP | K5058; **non** nello statuto 2026 (R1065): discrepanza |
| Canonical, consulenza | 2.400 $/giorno; SmartStart da 25.000 $; scheda personalizzata "custom" | Ubuntu Core, kernel Canonical | R1004 |
| Ubuntu Pro for Devices | "one-time fee per device" o annuale, 10-15 anni, prezzo non pubblico | distro Canonical | R1031, R1043, R1044 |
| Ubuntu Pro server (riferimento) | 500 $/macchina/anno | server | R1045 |
| Torizon (Toradex) | 0,30 $/mese/dispositivo "as low as"; Developer 2.500 $/anno | OTA + OS su moduli Toradex | R1013 |
| Mender, balena, Foundries.io | 34-291 $/mese (Mender); 159-1.439 $/mese (balena); Foundries "per-device", cifre non nel testo | OTA, non manutenzione kernel | R1001, R1014, R1011, R1012 |
| Wind River Linux LTS, Digi ConnectCore Security Services, Linaro, Pengutronix, Bootlin, Linutronix, Softeq | nessun prezzo pubblico | | R1007-R1008, R1015-R1019, R1022, R1047-R1052, R1066 |
| Freelance kernel/Yocto DACH | mediana 90 €/h netti; metà tra 80 e 100; Yocto 60-114 €/h | | R1032, R1033 |

Fatti nuovi rispetto a M4/K5/O3:
- **Digi** vende già un pacchetto "security services" annuale su moduli ConnectCore: Premium 4 rapporti/anno, 12 scansioni SBOM, 8 h consulenza + 8 h integrazione patch; Enterprise 16 h + 32 h, con Timesys Vigiles [fonte: R1017-R1019, R1022]. Il mercato compra "ore di integrazione patch" a pacchetto: è un formato di prezzo già accettato [deduzione].
- **I fabbricanti di moduli fanno già il merge continuo sui loro BSP**: PHYTEC "We apply all security patches newly released by the Linux community to our LTS releases in so-called nightly builds" [fonte: R1068]; embeddedTS: stable con test automatici "typically available in our linux-lts git repository within hours to a week of the kernel.org release" [fonte: R1028]; Toradex 8 release mensili di produzione [fonte: R1056]. Sono concorrenti per chi compra moduli loro, e sono la prova che il merge si automatizza [deduzione].
- **Wind River** dichiara di separare la manutenzione dal kernel del fornitore ("decouples BSP maintenance from vendor-specific kernels") e consegna hot fix mensili se non c'è RCPL in 45 giorni; tiene sotto controllo 17.788-25.191 CVE/anno e consegna 576-1.081 correzioni/anno (2019-2022) [fonte: R1015, R1016].

## (b) Quanto lavoro è un merge di stable su un BSP

- **Frequenza (calcolo mio, `R1_cra_stable.*`, finestra 1/12/2025-30/11/2026):** 6.12: 61 release, una ogni 6,1 giorni, 19.805 commit; 6.6: 46 release, una ogni 7,9 giorni, 15.285 commit [fonte: R1003 e ChangeLog kernel.org]. Commit che toccano aree NXP (imx, fsl, mxc, ...): 253 (1,28%) su 6.12, 221 (1,45%) su 6.6. È un indice grezzo del rischio di conflitti con le patch NXP, non una misura dei conflitti [deduzione].
- **Ore per merge: nessun dato pubblico.** Ciò che c'è:
  - Android: il merge LTS nel kernel comune "normally done immediately after the LTS release is posted" [fonte: R1073]; nel 2018 "a few weeks"; in due anni di stable "only encountered one regression"; i fornitori di SoC "do see merge conflicts with their out-of-tree code" [fonte: R1072]. Android 6.6 ha ~3.100 patch fuori albero [fonte: R1060].
  - linux-yocto 4.18.38 (2019): 165 commit, merge con 4 file in conflitto (codice già presente nel ramo), test di build su 4 architetture [fonte: R1075].
  - CIP: 1.000+ patch/mese riviste, 5 persone, "70% reduction in effort" con strumenti [fonte: M4067].
  - Red Hat a LPC 2025: "Growing divergence: economically infeasible to rebase, test, or maintain"; "Automation narrows the search space, humans validate correctness" [fonte: R1054].
  - NXP/Timesys: test di 2 release costa 32-120 k$ secondo le schede [fonte: M4044] → il costo vero è il **test sull'hardware**, non il merge [deduzione].
- **Ipotesi di lavoro (H, non misurate):** basso 136 h/anno (12 merge × 4 h + 22 backport × 4 h), medio 496 h, alto 2.816 h. A 90 €/h: 12.240 / 44.640 / 253.440 € per ramo per anno [`R1_cra_prezzi.out`]. Lo scarto di 20 volte dice che **senza misura vera non si può fissare un prezzo a ore**.

## (d) Modelli di prezzo (deduzione; il prezzo lo decide Mirko)

Calcolati in due modi in `calcoli/R1_cra_prezzi.py` e `.awk` (uscite uguali). Modo A = ore × tariffa; Modo B = prezzi di mercato.

| Modello | Numero | Regge la regola "pilot fisso, poi % del valore verificato"? |
|---|---|---|
| **M1 — canone per ramo BSP** | 11.553 €/ramo/anno (50% di Timesys) | Buono come pilot e come tetto; non è a percentuale |
| **M2 — per dispositivo** | per pareggiare M3: 13,22 €/disp./anno a 500 disp., 3,30 a 2.000, 0,66 a 10.000; Torizon 3,33 €/anno | Regge male: il lavoro dipende dal ramo, non dai dispositivi; il valore non si misura per dispositivo |
| **M3 — % del costo risparmiato** | 30% del valore verificato: base Timesys 3.638-6.608 €/ramo/anno; base fai-da-te 10.569-13.539 € | **Regge meglio**, se la base è un documento del cliente (preventivo Timesys/consulente o ore registrate) |

- **Pilot fisso:** 3.600 € (arretrato di 72 release, 40 h equivalenti) o 10.800 € (139 release, 120 h); un trimestre di Timesys vale 5.776 € [`R1_cra_prezzi.out`]. Consegna: ramo del cliente portato all'ultima stable, compilato e avviato sulla sua scheda, elenco delle CVE chiuse.
- **Poi M3 con tetto M1:** 30% del valore verificato, mai sopra il canone alternativo. Il valore verificato = (costo della base documentata) − (ore di revisione del cliente registrate × tariffa).
- **Il problema dei numeri:** per un solo ramo il ricavo è piccolo (3,6-13,5 k€/anno). Diventa interessante solo se lo stesso lavoro serve più clienti sullo stesso ramo NXP: N=5 → 33.038 €, N=20 → 132.152 €/anno [`R1_cra_prezzi.out`] [deduzione: il ramo lf-6.12 NXP è uguale per tutti, cambiano le patch del cliente].

## Le 7 domande (prima avvocato del diavolo, poi difensore)

### 1. Chi lo vende già?
- **Diavolo:** Timesys (NXP), Wind River, Canonical, Digi, Linaro, Pengutronix, Bootlin, Linutronix, Lynx, Softeq; PHYTEC/embeddedTS/Toradex lo regalano dentro il modulo [fonte: M4044, R1015, R1004, R1022, R1047, R1048, R1050, R1068, R1028, R1056]. CIP costa 9.242 €/anno [fonte: R1065].
- **Difensore:** nessuno pubblica un prezzo per ramo sotto i 23 k€ (l'unico pubblico è Timesys) [fonte: M4044]. CIP non copre le patch del fornitore e una nuova SoC aspetta fino a 18 mesi per entrare in SLTS [fonte: R1030]. I moduli PHYTEC/Toradex coprono solo chi usa i loro moduli, e Toradex sposta i 32 bit su mainline [fonte: R1056]: chi ha una scheda propria con chip NXP resta scoperto [deduzione].

### 2. Lo fanno in casa?
- **Diavolo:** sì, le aziende grandi hanno il team BSP; Android fa il merge "immediately" [fonte: R1073].
- **Difensore:** NXP stessa stima 90 k$/anno per una scheda fatta in casa [fonte: M4044, cifra del venditore]; i rami BSP restano indietro di 72-139 release [fonte: O3]: in pratica la PMI non lo fa.

### 3. Chi paga e quanto?
Il produttore (responsabile CRA). Riferimenti: 23.105 €/scheda (Timesys), 9.242 € (CIP senza patch NXP), 90 €/h freelance. Nostro prezzo: pilot 3,6-10,8 k€, poi 3,6-13,5 k€/ramo/anno con M3 [`calcoli/R1_cra_prezzi.*`, due modi].

### 4. Difendibile contro "lo rifaccio con Claude e open source"?
- **Diavolo:** sì, è rifacibile: embeddedTS lo fa con test automatici in ore [fonte: R1028]; git merge + build è standard [fonte: R1075].
- **Difensore:** il valore è nella prova sull'hardware e nello storico delle CVE chiuse per 5-10 anni [fonte: I5001 art. 13(8)-(9)], e nella libreria condivisa di risoluzioni dei conflitti sullo stesso ramo NXP per N clienti [deduzione]. Difesa debole se il cliente ha già un ingegnere che usa Claude: è un rischio vero.

### 5. Domande da investitore
- Quanti produttori europei con scheda propria su chip NXP/ST/TI e meno di 100 ingegneri? (non trovato)
- Perché pagano te e non Timesys, che è di NXP? (risposta possibile: prezzo 1/2-1/4 e paga a risultato)
- Come provi l'hardware del cliente senza averlo? (il cliente fa il test o manda la scheda)
- Cosa succede se il CRA slitta? (oggi nessun rinvio: R1061)
- Il ricavo per ramo è basso: quanti clienti per ramo servono? (vedi N=5/N=20)

### 6. Cosa va testato
1. Merge vero di 72-139 stable su `lf-6.12.y` NXP: ore, conflitti, quanti risolti da Claude senza errori (già nella prova 6 di O3? serve il sì di Mirko se è un lavoro nuovo).
2. Avvio su QEMU o su una scheda (spesa → sì di Mirko).
3. Tre colloqui con produttori: hanno un preventivo Timesys o di consulenti da usare come base M3? (scrivere a terzi → sì di Mirko).

### 7. Verdetto: **regge con condizioni**
- Il CRA è certo (11/12/2027, art. 14 già dall'11/9/2026), l'obbligo è di 5 anni, le multe sono alte [fonte: I5001, R1061].
- Esiste un prezzo di mercato pubblico (Timesys 23 k€/scheda) e un pavimento (CIP 9 k€ senza patch NXP), quindi c'è spazio per 4-13 k€/ramo/anno.
- **Condizioni:** (a) misurare le ore vere di un merge sul ramo NXP prima di fissare prezzi (oggi lo scarto è di 20 volte); (b) vendere a più clienti sullo stesso ramo, altrimenti il ricavo per cliente è troppo piccolo; (c) base del valore M3 scritta nel contratto (preventivo alternativo o ore registrate); (d) evitare chi compra moduli PHYTEC/Toradex/embeddedTS, che hanno già il merge incluso.

## Cosa non ho potuto verificare

- **Ore per merge su un ramo BSP:** cercato su LWN, Android, linux-yocto, CIP, LPC/ELC; trovato solo esempi (R1072, R1073, R1075, M4067), nessuna misura in ore.
- **Prezzi di Wind River, Digi, Lynx, Linaro, Pengutronix, Bootlin, Linutronix, Ubuntu Pro for Devices, Foundries.io, Torizon Enterprise:** pagine lette, nessun prezzo; DigiKey e Mouser bloccati (R1020, R1035-R1039); pagina prezzi Timesys 404 (R1005).
- **Il prezzo Timesys è del 2020** (M4044): non so se vale ancora.
- **Tariffa per scheda CIP:** 20.000 $ nella pagina 2022 (K5058), assente nello statuto 2026 (R1065). Non so quale vale oggi.
- **Conflitti veri con le patch NXP:** l'1,3-1,5% è un indice grezzo; serve il merge vero (domanda 6.1).
- **Quanti clienti per lo stesso ramo NXP esistono:** non trovato in pubblico.
