# Esperimento 1: spegnere il dev server rompe l'anteprima dell'app builder?

Blocco 1, passo 1. Autorizzato da Mirco il 12/12/2026 ("Si" al blocco 1 senza chiave API).

## Domanda
Negli app builder l'utente guarda l'anteprima dell'app mentre l'agente aspetta il modello. Se durante l'attesa
spegniamo il dev server (per liberarne la RAM), cosa vede l'utente? E quanto costa riaccenderlo?

## Ambiente copiato da un app builder open source
Open Lovable (github.com/firecrawl/open-lovable, commit 806b8072): `lib/sandbox/providers/e2b-provider.ts`
- app React + Vite 4 + Tailwind 3, avviata con `npm run dev` (`vite --host`), porta 5173, `hmr: false`;
- il riavvio del dev server esiste gia' nel prodotto (`restartViteServer`: `pkill -f vite`, poi `npm run dev`);
- l'anteprima e' un iframe che viene ricaricato dopo che il codice generato e' stato applicato
  (`app/generation/page.tsx`, righe 954-960).

## Cosa misuriamo (script `script/prova_anteprima.cjs`, browser Chromium con Playwright)
1. avvio a freddo del dev server (ms fino alla prima risposta 200 su `/`);
2. RAM del dev server (somma VmRSS di npm + sh + vite);
3. con il dev server spento, nella pagina gia' aperta: il titolo resta visibile? un click che cambia solo lo stato
   React funziona? un pezzo di pagina caricato al volo (import dinamico) si carica? l'app resta in piedi dopo
   quel fallimento? una ricarica della pagina funziona?
4. riavvio: ms fino alla prima risposta, ms fino alla pagina disegnata, pezzo caricato al volo dopo il riavvio.
3 prove. Secondo modo per i tempi: ciclo shell indipendente con `curl` e `date +%s%N`.

## Cosa NON dice
App minuscola (pochi file): su un'app vera il primo caricamento dopo il riavvio puo' costare molto di piu'.
Non misura Next.js o altri dev server. La RAM di un dev server su un'app vera non e' questa.
