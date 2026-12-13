# Registro delle idee (ricerca dal 13/12/2026 sera al 14/12/2026 12:00)

Ogni idea guardata, con l'esito e il perché. Le fonti sono in `fonti/` (testo intero della pagina, con URL e data in testa).
I quattro controlli per ogni idea: (1) chi la vende già e quanto bene; (2) se i clienti se la fanno in casa;
(3) chi paga e quanto; (4) se regge contro "lo rifaccio con Claude e open source".

Vincoli fissi (CLAUDE.md): solo software costruito da Claude; niente licenze, pilot a prezzo fisso poi percentuale del
risparmio verificato; niente esperti pagati.

"Stile Olix" (glossario di `docs/handoff.md`): un mercato già validato (si spende già), attaccato in un modo diverso e
più furbo di quello dei grandi. Un concorrente che esiste non è motivo di scarto: prova la domanda (Mirko, 13/12 sera).
Si scarta solo se non c'è un vantaggio chiaro o un segmento diverso con soldi veri.

| # | Idea | Esito | Perché (fonti) |
|---|---|---|---|
| 0 | Fenvix: liberare la RAM delle sandbox degli agenti fermi | candidato, da valutare con lo stesso metro degli altri | Un concorrente (ScaleOps, dal 26/11/2026) prova che c'è domanda: non è motivo di scarto. Si scarta solo se non c'è un vantaggio chiaro o un segmento diverso con soldi veri (Mirko, 13/12 sera) |

## Primo giro largo (13/12, 20:05-20:15 ora italiana): 6 temi, messo da parte, non scartato

Alle 20:07 Mirco ha cambiato obiettivo: continuare con Fenvix e trovare cosa facciamo di diverso da ScaleOps nello
stesso mercato. Il primo giro resta qui come materiale: nessuna di queste idee è stata "uccisa"; è solo ferma.
Le schede intere sono in `temi/`. Nessuno dei sei file è passato da gstack né dal revisore esterno: non valgono come
risultato finché non ci passano.

| Tema | Pagine lette intere | Bloccate | Candidati più forti (secondo il ricercatore, da rivedere) |
|---|---|---|---|
| A memoria (DRAM scarsa) | 38 | 13 | memoria a livelli DRAM+NVMe per KVM/Proxmox (hosting, MSP); stile MEXT su qualsiasi CPU |
| B GPU e inferenza | 30 | 10 | ridurre la bolletta a token, pagati a percentuale |
| C energia | 44 (+4 in parte) | 13 | magazzini frigoriferi industriali in Italia (spostare il freddo sulle ore a basso prezzo) |
| D risparmio a percentuale | 34 | 9 | tagliare la bolletta Datadog alle aziende medie, a percentuale |
| E spesa token LLM | 38 | 9 | pilota automatico degli impegni di capacità AI (Bedrock/Azure) |
| F oltre l'infrastruttura | 29 (+2 quasi intere) | 10 | valutazione delle CVE del kernel e VEX per il Cyber Resilience Act |

## Giro 2 (13/12, 20:20-20:35 ora italiana): Fenvix contro ScaleOps

Schede in `temi/G1-*.md` ... `temi/G4-*.md`. Non ancora passate da gstack né dal revisore esterno.
Pagine lette intere (dichiarate dai ricercatori): G1 48, G2 41, G3 49, G4 27. Prima sintesi, da rivedere:
- ScaleOps: swap degli agenti solo su EKS con Karpenter per motivi tecnici documentati (swap di Kubernetes legato alla
  richiesta di memoria; resize vietato con swap; GKE e AKS senza la leva giusta). Prezzo AWS Marketplace 4.167 $/mese
  fissi più 9 $ per unità. Nessun cliente nominato per la funzione agenti.
- Ricerca Ambar: un recupero "stile ScaleOps" porta già 5,2 volte più agenti per server; i segnali del modello
  aggiungono solo +3/+14% di densità (ma molto meno rallentamento). Quindi "segnali invece di comportamento" da solo
  non batte ScaleOps sulla densità.
- Metodo più forte trovato: togliere la memoria uguale tra sandbox (AgentZip -88,55% contro -51,24% di KSM+zswap),
  che un operatore per pod come ScaleOps non fa. Da verificare.

## Giro 3 (dalle 20:40): mappa dei mercati emergenti (richiesta di Mirco delle 20:16-20:18)
