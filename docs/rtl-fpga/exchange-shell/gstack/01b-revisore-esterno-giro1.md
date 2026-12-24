# Revisore esterno sul piano, giro 1 (23/12/2026)

**0 critici / 0 alti / 1 medio / 4 bassi. PULITO.** Un'altra istanza di Claude, solo file e domanda. Rapporto accorciato da Claude: i rilievi ci sono tutti.
Ha costruito un prototipo (il vero `fnxs_scambio` dietro cinque registri da due posti): 43 casi diretti e 48 corse a caso, 0 sbagliate senza il controllo di `niente` sulle porte.

| | Rilievo | Prova | Esito |
| --- | --- | --- | --- |
| 1 medio | la prova 4 boccia un modulo giusto, e il piano non dice che cosa cambiare | 41 su 43 e 36 su 36 fallite con il banco com'è | corretto |
| 2 basso | il caso diretto 25 ammette 5.000-5.002 cicli fra due letture | 5.003 e 5.007 con letture più lunghe | corretto |
| 3 basso | il bit di memoria si accende dopo la prima lettura di BAR0 | `fpga_pci_bar_attach` non lo accende | corretto |
| 4 basso | fonte sbagliata per i segnali fissi | come L3 di gstack | corretto |
| 5 basso | caso `HR` 1 e `DT` 2 tolto senza dirlo | come H1 di gstack | corretto |
