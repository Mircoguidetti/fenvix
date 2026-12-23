# Sintesi di prova, giro 14: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/1/1, `review` 0/0/0/2). Una istanza di Claude nuova, solo sulle correzioni del giro 13 (`b2e9332e`). Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tabella dei passi con 11 guasti messi apposta; `core_di` e `larghi` su 11.418 registri della rete vera.
- NON verificato: `--prova-larghi`, rete 8 × 8, Vivado, AWS; alcune sezioni lunghe delle skill lette solo in parte.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | la prima sintesi non ci sta, la seconda è "sotto": i documenti dicono B, il programma un'altra correzione (150/170/170/200) | righe "NON RIESCE" nella tabella; il tentativo si conta dalla prima sintesi andata male, per qualsiasi dei tre motivi |
| B1 | costo del piano B con l'eccezione: tre sintesi, non due | scritto in `CONFRONTO-D4.md` |
| B2 | cambiando insieme programma e piano, 6 guasti su 10 passano `--prova` | la prova ha la tabella attesa scritta una seconda volta a mano: 11 guasti su 11 presi |
| B3 | con `host` = `?` alla terza sintesi esce un avviso inutile | solo alla seconda |
