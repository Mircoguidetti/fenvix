# plan-eng-review di PIANO.md §5 (26/12, 17:19 UTC)
Skill `plan-eng-review` di gstack (commit `759ed42`), seguita a mano. Decisioni "decise da Claude, da rivedere".
- **Serve?** Sì: è la strada più corta dal risultato di oggi (1,3-2,2%) alla soglia, e non tocca il compilatore: `--seeds` con più semi c'è già.
- **Il già fatto si riusa?** Sì: stesse divisioni, stesse macchine, stesso confronto con il chip. In `lr10.sh` cambia solo che SEED può essere `1-6`.
- **Rischio di ingannarsi:** `time2-3-0.005` è stata scelta guardando i semi 1-3, e la stima viene dai semi 1-6. Per questo la soglia va passata anche sui semi 7-12, che nessuno ha visto, e `words-1` riceve gli stessi 6 semi.
- **Limite di 6 ore:** un seme per 8 FPGA costa 21-30 minuti (log di `time2-3-0.005`), sei semi 2-3 ore, più circa 45 minuti per il resto. Il lavoro si ferma da solo a 350 minuti.
- **Rilievi:** 0 critici, 0 alti. Uno medio, corretto nel piano: due programmi per parte sono pochi per una mediana, quindi si chiede il 2% in tutti e due.
