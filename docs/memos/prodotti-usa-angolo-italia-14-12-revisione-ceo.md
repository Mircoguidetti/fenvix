# Revisione gstack `plan-ceo-review` del memo `prodotti-usa-angolo-italia-14-12.md` (14/12/2026)

Skill: `plan-ceo-review`, profondità "solo strategia" (è un memo di ricerca, niente codice). Modo: **HOLD SCOPE**
(output dello strumento `gstack-ceo-mode-handoff`: "Mode: HOLD SCOPE; approved decisions: none."). Scelta del modo:
deciso da Claude, da rivedere. Motivo: il memo risponde a una richiesta precisa di Mirco (1-3 coppie o nessuna);
allargarlo (EXPANSION) aggiungerebbe aree non chieste, ridurlo toglierebbe coppie che passano il filtro.

Le sezioni 3 (sicurezza), 5 (qualità del codice), 7 (prestazioni), 9 (rilascio) e 11 (UI) sono applicate a livello di
capacità: per un memo di ricerca non c'è codice; dove non c'è niente da dire è scritto.

## 0A. Premessa

- Problema vero: Mirco vuole una direzione con mercato provato e difendibile, alternativa o parallela agli agenti.
- Costo del non fare: si continua a cercare senza una lista corta di candidati confrontati con lo stesso metro.
- Il memo risolve il problema direttamente (lista corta con prove), ma **non** prova la cosa più importante: che un
  cliente paghi noi. È dichiarato nella sezione "NON verificato".

## 0B. Cosa esiste già (riuso)

- Metodo e strumenti dei giri 1-14 (`istruzioni-ricercatori.md`, `strumenti/prendi.py`): riusati.
- Registro: le coppie già viste (Q1 recupero SdI, N3 NIS2 debole, I5/K5 CRA) non sono rifatte; NIS2 è ripresa con fatti
  nuovi (UE2, UE4).

| Righe di realtà | Esito |
|---|---|
| premise-table | finding corretto: Vanta 400 M$ era scritto "CEO"; la fonte UE4037 è Sacra che riporta il dato. Drata 160 M$ è stima Sacra. Corretto nel memo. `unverified=0` sulle cifre del memo: ognuna ha la riga nella scheda (controllate con grep: UE4 r.43-44, 87-92, 122; UE7 r.40-47, 118, 125, 144, 152, 161; UE6 r.65, 98, 108, 72, 132; UE5 r.45, 52, 72, 110, 160) |
| already-done | pass: nessun memo precedente su "prodotti USA + angolo italiano" (`grep` in `docs/memos/`, `registro.md`) |
| surface-check | n/a: nessun comando o API nel memo |
| binding-decisions | finding corretto: `CLAUDE.md` dice "Idea attiva: agenti AI"; il memo ora dice esplicitamente che non la cambia |
| numbers | pass: i numeri nuovi vengono dai calcoli UE4-UE7/UE1-UE3 rifatti in awk; quelli dei venditori sono marcati |
| deferred-asks | pass: Mirco ha chiesto 1-3 coppie o nessuna; il memo dà 4 con classifica e raccomanda 2 |
| pr-count | n/a: nessuna PR |

## 0C. Stato desiderato

```
  OGGI                          QUESTO MEMO                        TRA 12 MESI (ideale)
  38 coppie viste a caso   -->  4 che passano il filtro, 2   -->   1 coppia con un cliente pilota
  filtro cambiato a metà        raccomandate, prova per            pagante e un prodotto che regge
                                ognuna, KILL/CONTINUE              la manutenzione delle regole
```

Il memo va nella direzione giusta. Nessuna scelta di approccio da fare (0D): "No new approach decision was needed".

## 0G/0I. Analisi HOLD SCOPE e domande nascoste

1. Il memo mescola due cose: coppie che passano il filtro e coppie che reggono il vincolo di prezzo. **Accolto:** la
   tabella ha la colonna "Prezzo a %" e la raccomandazione lo usa.
2. Le prove per arrivare a "forte" richiedono un sì (la 2 richiede anche uno studio: è un contatto esterno). **Accolto:**
   scritto nel memo.
3. Rischio non scritto: Vanta può localizzare l'Italia come ha fatto con la Germania (BSI C5). **Aggiunto** al memo.

## Sezioni 1-10 (livello capacità)

1. **Struttura (architettura dell'argomento):** filtro → classifica → schede → scarti → raccomandazione → KILL. Regge.
2. **Mappa degli errori (cosa renderebbe sbagliato il verdetto):**

| Errore possibile | Cosa lo scatena | Effetto sul verdetto | Come si scopre |
|---|---|---|---|
| Formalize raccoglie già le prove in automatico sulle misure ACN | sua documentazione o demo | coppia 1 scende a "non passa" sul punto 4 | leggere la doc delle integrazioni (prova scritta) |
| TeamSystem fa il controllo a posteriori su tutti i dipendenti | brochure bloccata UE7029 | coppia 2 si restringe agli studi non TeamSystem | leggere la brochure o la doc tecnica |
| Il non usato degli esoneri è quasi tutto non recuperabile | requisiti non provabili dopo | valore della coppia 2 crolla | prova su flussi veri |
| Le strutture sanitarie scoperte sono poche | dati regionali | coppia 3 piccola | monitoraggi regionali |
| Un cliente non paga una percentuale | nessun cliente sentito | tutte | pilot |

3. **Sicurezza:** nessun dato non pubblico nelle ricerche; nessun contatto. Pass.
4. **Casi limite:** le soglie KILL sono scelte da Claude e marcate "da rivedere". Pass.
5. **Qualità:** n/a (nessun codice).
6. **Test:** ogni numero ha un programma rifatto in awk (calcoli UE1-UE3, UE4-UE7). Pass.
7. **Prestazioni:** n/a.
8. **Osservabilità:** fonti salvate intere con URL e data in testa. Pass.
9. **Rilascio:** n/a.
10. **Traiettoria:** la coppia 3 è in gran parte una tantum (fondi PNRR fino ad agosto 2026): scritto nel memo.

## Voce esterna (seconda opinione)

Codex non è installato (`CLAUDE.md`). Si usa un'altra istanza di Claude che riceve solo i file e la domanda. Esiti nel
registro della revisione in fondo al memo.

STATUS: DONE_WITH_CONCERNS (nessun cliente sentito; le prove per arrivare a "forte" aspettano il sì di Mirco).
