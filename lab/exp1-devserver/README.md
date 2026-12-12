# Esperimento 1 (12 dicembre 2026): spegnere il dev server rompe l'anteprima dell'app builder?

Piano: `PIANO.md`. Rivisto prima di partire con plan-eng-review di gstack e revisore esterno (11 osservazioni, tutte
applicate: porta libera prima di ogni avvio, controllo che il server sia davvero spento, caso "la pagina si ricarica da
sola", prova a freddo vera, PSS al posto della sola RSS, secondo modo che misura anche i file della pagina).
"MiB" = 1048576 byte.

## Come
- App copiata da Open Lovable (commit 806b8072, `lib/sandbox/providers/e2b-provider.ts`): React 18 + Vite 4.5.14 +
  Tailwind 3, `npm run dev`, `hmr: false`. Due pulsanti: un contatore (solo stato React) e una pagina "extra" caricata al
  volo (import dinamico).
- `script/prova_anteprima.cjs` (Chromium con Playwright): apre l'anteprima, spegne il dev server con lo stesso effetto di Open Lovable
  (Open Lovable usa `pkill -f vite`; lo script usa `pkill -f "node_modules/.bin/vite"` e chiude il gruppo di `npm`), aspetta 5 s, prova la pagina, riaccende e guarda cosa succede.
  Tre casi: A senza ricaricare, B pagina extra con server spento, C ricarica con server spento.
- 3 prove a caldo (`risultati/caldo*.json`) e 1 a freddo (`risultati/freddo1.json`): cache `.vite` cancellata e cache
  dei file svuotata a mano prima della prova (`sync; echo 3 > /proc/sys/vm/drop_caches`, da root; lo script non lo fa).
  A freddo l'avvio (301 ms) non è più lento del caldo; si vede solo sulla prima pagina (324 ms contro 92-147).
- Secondo modo: `script/verifica_tempi.sh` (shell e curl, misura anche i file della pagina) e
  `script/verifica_awk.sh` (RAM ricalcolata processo per processo). Riassunto: `python3 -I script/analisi.py risultati`.

## Risultati [misurato]

Controlli: i tempi sono misurati due volte con strumenti diversi (Playwright e shell): valori simili, non uguali.
La RAM è una sola misura; `verifica_awk.sh` ricontrolla solo la somma processo per processo.

| | Valore |
|---|---|
| RAM del dev server (npm + sh + vite + esbuild), PSS | 154-158 MiB a caldo, 186 MiB a freddo |
| stessa, RSS (conta due volte le pagine condivise) | 208-212 MiB a caldo, 241 MiB a freddo |
| Riaccensione fino alla prima risposta | 226-380 ms (Playwright, `riavvio_ms`), 274-508 ms (shell) |
| Riaccensione fino a pagina servita (HTML + main.jsx + App.jsx + index.css) | 532-672 ms a caldo, 726 ms a freddo (shell) |

Cosa vede l'utente (4 prove su 4, stesso esito):

| Caso | Esito |
|---|---|
| A. Server spento, pagina già aperta | La pagina resta visibile. I click che non chiedono file al server funzionano. |
| A. Quando il server si riaccende | **La pagina si ricarica da sola e perde lo stato** (contatore da 2 a 0). Lo fa il client di Vite anche con `hmr: false` (`node_modules/vite/dist/client/client.mjs`, righe 280-290: "polling for restart..." poi `location.reload()`). |
| B. Pagina extra aperta con server spento | Non si carica, e **l'app di prova sparisce** (il titolo non è più visibile). Spiegazione probabile, non misurata a parte: l'app non ha un ErrorBoundary di React. |
| C. Ricarica con server spento | Errore (connessione rifiutata; dietro il proxy di E2B sarebbe una pagina 502, non verificato). |

## Lettura
- Spegnere il dev server durante l'attesa del modello **non rompe l'anteprima finché l'utente guarda o usa parti
  già caricate**. Si rompe se l'utente apre parti nuove o ricarica.
- La ricarica automatica alla riaccensione costa all'utente lo stato della pagina. In Open Lovable l'anteprima viene già
  ricaricata dopo ogni modifica dell'agente (`app/generation/page.tsx`, righe 954-960), quindi lo stato si perde già a
  ogni turno: il danno nuovo è una ricarica in più, in un momento diverso.
- La riaccensione costa circa 0,5-0,7 s fino alla pagina servita, su questa app minuscola. Open Lovable, quando riavvia Vite da solo, aspetta invece un tempo fisso:
  2 s dopo `pkill` e 10 s di `viteStartupDelay` (`config/app.config.ts`, riga 45).
- Idea per i tre problemi (non provata): un sostituto leggerissimo del dev server che, mentre il vero è spento, tiene
  aperta la connessione del client Vite e serve dalla cache i file già trasformati. Niente ricarica, niente pagina
  bianca, ricarica possibile.

## Cosa non dimostra
- App minuscola: su un'app vera la RAM del dev server e il tempo per servire la pagina dopo la riaccensione sono più
  grandi.
- Solo Vite 4, in locale, senza la sandbox E2B e il suo proxy. Non misurati Next.js e altri dev server.
- Non misura se gli utenti usano davvero l'anteprima durante l'attesa del modello.
- La pagina bianca del caso B dipende dall'assenza di un ErrorBoundary: non abbiamo verificato quante app generate
  ne abbiano uno.
