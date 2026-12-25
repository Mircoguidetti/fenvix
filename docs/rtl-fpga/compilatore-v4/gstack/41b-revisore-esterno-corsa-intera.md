# Revisione esterna: own1.diff e own2.diff (checkout e847b513)

**PULITO.** CRITICO 0, ALTO 0, MEDIO 0, BASSO 4.

## BASSO
**B1. Il conto dei cambiamenti a macchina è sbagliato di uno.** `RISULTATI-compilatore-v4.md:37`: "visti 4.068 su 4.069 [...] parti 2 e 15, altri 508".
- Prova: `coverage_check.py` divide con `todo[i::18]`. Su 4.577 le parti 2 e 15 sono 255 + 254 = **509**, le altre 16 sono **4.068**.
- L'ultima riga di `coverage-mutants.txt` dice "seen in all: 4068", ma nell'elenco c'è anche `'nobody': 1`, cioè quello sfuggito. Le voci sommate fanno 4.068 con lui dentro.
- Giusto: visti **4.067 su 4.068**, altri **509**. Va corretta anche la riga "seen in all" del log. Attenzione allo stesso errore quando si sommano le parti 2 e 15.

**B2. `RISULTATI-lotti-invii.md:120` dice ancora che A3 "aspetta l'innesto A".** L'innesto è entrato (`5bbe2b14` è antenato di HEAD). PASSAGGIO e CONSEGNA sono corretti, questa riga no, e PASSAGGIO §3 la fa leggere a chi fa A3.

**B3. `RISULTATI-compilatore-v4.md:180`: "`coverage-mutants.txt` è quella del giro 8".** Non è più vero: own2 ha sostituito quel file con la corsa 51755957415 sul commit `79b2b5df`.

**B4. `RISULTATI-compilatore-v4.md:37`: "(oggi 289)" e "4.866 con i lotti" non sono i numeri di oggi.** Contati con `read_mutants()` e `mutations()` sul checkout: **292** righe in elenco e **4.933** cambiamenti. 289 e 4.866 valgono per `79b2b5df`: basta scrivere il commit al posto di "oggi".

## Controllato e giusto
- **`cuts`:** rifatta, 3.000 su 3.000, numeri uguali al log e ai RISULTATI (260, 128 su 894, 66, 140, 9 casi da 7 gruppi). In una copia, con un limite a 4, 5 e 6 in `cut_long`: 57, 33 e 9 sbagliati, come scritto.
- **`command`:** passa. In una copia, con `11**9` al posto di `10**9` in `compila4.py`, fallisce proprio su `0.0000000005`; quello vecchio, `0.0000000001`, non bastava. Lo sfuggito è chiuso davvero.
- **Log e RISULTATI:** guasti 261 e 261, tutti presi; motivi 267 + 22 = 289; P1, P2, `room`, `riparto` e `disco` uguali. `coverage_check.py rules` e `golden.py` finiscono senza errori sul codice con l'innesto A.
- **PASSAGGIO.md:** merge `5bbe2b14`, gli 8 file della modifica 2, i file della modifica 5, i programmi delle immagini citati, `sources.py check` (76 file uguali), `QUEUE` 512, massimo 72, circuito da 256 o 512, fonte del permesso per Actions: tutto giusto. Nessuna riga porta a un lavoro sbagliato.
- **Workflow:** la riga cambiata aggiunge solo i nuovi tentativi; l'impronta del file scaricato si controlla ancora.
- **Segreti:** cercati chiavi, token, password, email, percorsi personali e indirizzi IP nelle righe aggiunte: niente.

## Non controllato
Le corse su GitHub (letti solo i log nel repo), le parti 2 e 15 (dichiarate: "finita e letta" in CONSEGNA sarà vero solo con quelle), le prove lunghe e i 90 guasti dei lotti (solo log), `prove_circuits.py` e `changed_mutants.py` (letto, non lanciato), il rifiuto di un circuito da 256 (letto in `carica4.py` e nei RISULTATI di fewer-bram), i rapporti in `gstack/`.
