# gstack plan-ceo-review del memo `docs/memos/angolo-servito-male-gpu-14-12.md` (14/12/2026)

Skill: `plan-ceo-review`, letta per intero `sections/review-sections.md`. Profondità: solo strategia (richiesta:
"è giusta la scelta"). Lavoro autonomo: ai punti di approvazione scelgo la raccomandazione, "deciso da Claude, da
rivedere". Nessun documento di office-hours nello stato gstack: c'è il registro `AN-office-hours.md`, usato come
premesse.

## Audit iniziale
- Ramo `claude/agenti`, ultimo commit `b5a2b71` (memo Azure DevOps). Nessuno stash. Nessun TODOS.md.
- Memo collegati: `angolo-blacksmith-ubicloud-14-12.md` (scelta Azure DevOps, GPU scartata),
  `copia-prodotto-angolo-14-12.md`, `confronto-blacksmith-proxmox-14-12.md`.
- Ricerca del panorama: fatta con WebSearch (Aside non presente), 71 fonti `AN` salvate.
- Codex non installato: la voce esterna è un'istanza nuova di Claude (fallback nativo della skill e regola CLAUDE.md).

## Step 0
**0A Premessa.** Problema vero: trovare un angolo dove copiare un prodotto che incassa (Blacksmith) con un motivo per
essere scelti diverso dal prezzo. Il memo risolve il problema direttamente per la parte "angolo" (GPU non servita,
fonti AN003, AN020, AN060), ma solo per procura per la parte "la gente paga quanto" (prezzi e clienti nominati, non
spesa totale). Costo di non fare niente: si resta con l'idea Azure DevOps, che i fatti nuovi (AN055) indeboliscono.

**0B Cosa esiste già.** Nel repo: calcoli BU (Azure DevOps), schede W4/Y3 (GPU scartata). Nessun codice riusabile per
la GPU. Fuori: Ubicloud open source (AN006) per la parte runner.

Righe di realtà (strategia):
- premise-table: premesse 1-6 di `AN-office-hours.md`; non verificate: spesa totale del mercato (premessa 2 solo
  in parte). `unverified=1`.
- already-done: `git log origin/claude/agenti -- docs/memos/angolo-servito-male-gpu-14-12.md`: nessun risultato,
  il memo è nuovo.
- surface-check: n/a (nessun comando o API proposto, salvo le pagine pubbliche controllate: Buildkite vLLM 200).
- binding-decisions: CLAUDE.md "Autorizzazione" punto 3 (cambiare idea è di Mirko): il memo lo dice.
- numbers: tutti in `AN_calcoli.py` e rifatti in `AN_calcoli.awk`; uscite uguali.
- deferred-asks: le 12 domande del coordinatore sono tutte nel memo per le idee 1-3.
- pr-count: n/a (nessuna pull request).

**0C Stato sognato.**
```
  OGGI                          QUESTO MEMO                         TRA 12 MESI
  idea Azure DevOps scelta  ->  angolo GPU con metodo diverso,  ->  servizio di CI su GPU a fette con pesi
  senza prova                   prova G-0 a 0 € da fare             pronti, clienti AI paganti, numero di risparmio
```

**0D.** Nessuna nuova scelta d'approccio necessaria.

**0E Modo.** HOLD SCOPE (richiesto negli argomenti). Il memo è un documento solo: tenere fermo lo scopo e cercare buchi.

**0G HOLD.** Complessità: un memo, due file di calcolo. Minimo per l'obiettivo: già quello.

**0I Interrogazione nel tempo (per chi farà la prova G-0).**
- Ora 1: serve sapere come si leggono i registri dei job di vLLM su Buildkite (pagina pubblica, elenco build visibile).
- Ore 2-3: ambiguità: come separare "scaricamento pesi" da "test" nei registri senza marcatori.
- Ore 4-5: sorpresa possibile: vLLM ha già la cache, quindi serve un secondo gruppo di progetti senza cache.
- Ore 6+: servirà sapere la memoria GPU usata, che spesso non è nei registri.

## Sezioni 1-10 (profondità strategia)
1. **Architettura (del servizio proposto).**
```
 GitHub job (runs-on: etichetta GPU) -> nostro orchestratore -> server GPU noleggiato
                                                     |-> fetta MIG 24 GB (stesso cliente) / vGPU (clienti diversi, scheda Server)
                                                     |-> disco locale: pesi modelli pubblici + cache kernel
```
   Rilievo (ALTO, già nel memo dopo la verifica): l'isolamento tra clienti sulla scheda di Hetzner non è
   supportato (AN072, AN074). Il memo lo tratta come rischio con due strade. Chi realizza deve provare: costo della
   licenza vGPU e disponibilità a noleggio di schede "Server Edition".
2. **Errori e recupero (a livello di capacità).** Fetta occupata -> coda (il motivo "niente attesa" cade se le
   GPU sono poche); peso non in cache -> scaricamento normale; test > 24 GB -> GPU intera. Chi realizza deve provare
   che la coda resti sotto quella di GitHub. Nel memo manca la frase "test più grandi di 24 GB vanno su GPU intera":
   MEDIO, da aggiungere.
3. **Sicurezza.** Codice di altri su GPU: isolamento (vedi 1). Pesi dei modelli condivisi solo se pubblici: il memo
   lo dice ("pesi dei modelli pubblici"). OK.
4. **Dati e casi limite.** Modelli privati dei clienti non si condividono: implicito; OK.
5. **Qualità (del memo).** Coerenza con il memo precedente dichiarata con fatti nuovi (domanda 11). OK.
6. **Prove.** G-0 misura il valore del metodo, non se la gente paga. Rilievo MEDIO: il memo dovrebbe dire che una
   prova a 0 € sulla spesa non esiste (niente contatti con clienti) e che la prova di pagamento resta indiretta.
7. **Prestazioni.** Una fetta ha 1/4 della potenza: scritto nei rischi. OK.
8. **Osservabilità.** n/a per un memo.
9. **Rilascio.** n/a (nessun lancio); il primo passo è G-0, con il sì di Mirko.
10. **Traiettoria.** Rischio che GitHub o Blacksmith aggiungano GPU: scritto. Rischio prezzi GPU in salita: scritto.

Sezione 11: SALTATA (nessuna interfaccia).

## Registro delle decisioni
| ID | Contratto e prova | Attuale | Proposto | Stato | Approvazione |
|---|---|---|---|---|---|
| D1 (memo) | scelta idea 1 | GPU a fette | — | deciso da Claude, da rivedere | regola lavoro autonomo |
| D2 (sez. 2) | test > 24 GB | non scritto | aggiungere "GPU intera" | approvato, deciso da Claude | regola lavoro autonomo |
| D3 (sez. 6) | prova di pagamento | implicita | scrivere che resta indiretta | approvato, deciso da Claude | regola lavoro autonomo |

## Rilievi propri
0 critici, 1 alto (isolamento sulla scheda Hetzner: già verificato e scritto nel memo), 2 medi (D2, D3: corretti nel
memo), 0 bassi.

## Voce esterna
Vedi la sezione "Revisione" del memo.
