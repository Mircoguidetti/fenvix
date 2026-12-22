# Codice del core v4, giro 2: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 4 bassi. Un'altra istanza di Claude, con solo i file e la domanda.
Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: letto tutto; misure mai provate (5 × 1 con L 16, 1 × 4 con L 5 e DP 16): 844 casi, 0 errori; 1.465 programmi suoi pieni di
  `XSEND`, 0 errori, conto delle code mai superato; N = 70.000 e N = 2^32 − 1; 78 programmi delle prove e i due chip validi per il
  contratto; 9 guasti suoi: 5 presi, 3 che non cambiano il risultato, 1 buco (B4).
- NON verificato: area, frequenza, shell; prove e guasti interi; i chip contro l'interprete; il toro 12 × 8.
- **Nessun programma valido che l'RTL sbagli, nessun blocco.**

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 MEDIO | il caricatore accetta in silenzio programmi che il contratto vieta e che si vedono solo eseguendo (6 esempi: cassetta di partenza sbagliata, lotto con un altro registro, temporaneo usato nel Vcycle dopo...). RTL e modello C++ sono d'accordo fra loro, quindi il banco non lo vede | ogni programma di `prove4.py` e di `chip4.py` esegue prima due Vcycle nel modello del contratto; il modello C++ controlla padroni, copie e cassette alla partenza; progetto corretto |
| B1 | `scambio_massimo` non è un limite alto: 35, 41, 50 contro 61, 147, 236 misurati | si conta dall'ultimo `XSEND` del lotto; prova `scambio`, forma "misto" |
| B2 | CN = 9 e XF = 48 danno valori sbagliati senza errore | come 13-B1 |
| B3 | una parola di ingresso che nessuno usa non viene detta (ISA §8) | `Caricatore.avvisi` |
| B4 | nessuna corsa da 64 Vcycle o più: N a 6 bit passa | `limite_corsa`: 70.000 Vcycle e N = 2^32 − 1; guasti "N a 6 bit" e "N a 16 bit" |
