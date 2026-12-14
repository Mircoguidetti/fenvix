# RAM DDR4 vecchia riusata con CXL: controllo "chi lo fa già" (14/12/2026)

Ricerca fermata da Mirco a metà. Qui solo quello che è stato letto nelle fonti salvate in
`docs/ricerca-idee/fonti/cxl-ddr4-14-12/`. Nessuna revisione esterna fatta. Niente calcoli fatti.

## Cosa vendiamo e a chi (una riga)
DDR4 dismessa, testata e certificata da un nostro software, montata su schede CXL e venduta come RAM in più
a chi non è un hyperscaler.

## Chi lo fa già (letto)
- **Penguin Solutions (SMART Modular)**: il 12/11/2026 ha presentato SMART CXL-8F2W-D4, scheda CXL 2.0 con 8 DDR4 RDIMM
  (controller Marvell Structera X), più programma di recupero DDR4 dai refresh o dai rivenditori, più collaudo "Zefr"
  della RAM del cliente. Venduta "for qualified customer opportunities", prezzo non pubblicato. [penguin2.txt, pcvenus_penguin.txt]
- **Sims Lifecycle Services (ITAD)**: recupera DDR4 da server dismessi di un "global hyperscaler" per riuso in CXL,
  "10,000 memory modules every day". [sims1.txt]
- **Marvell**: Structera X 2404 (DDR4) in spedizione dal 2024; 3406 (DDR4, 6 canali, fino a 9 TB) campioni Q1 2027.
  Il VP Malik: "The first and foremost important use case within CXL is the recycling of DDR4". [marvell_toms.txt, marvell_hwb.txt]
- **Meta**: ASIC Vistara, CXL 2.0 con DDR4 riciclate su server EPYC Turin, "across millions of servers" (Tom's Hardware). [marvell_toms.txt]
- Già notato prima: Microsoft (Pond, GreenSKU), AMD Venice [M2-concorrenti-memoria.md].

## Esito del controllo
Il prodotto descritto (recupero + test/certificazione + scheda CXL) è già venduto da Penguin Solutions e fatto su
scala da Sims per un hyperscaler. Non è una conclusione sull'intero tema RAM: è solo il controllo su questa idea.
Non verificato: prezzi DDR4 usata/DDR5 (pagine scaricate in ebay_*.txt, trendforce_4q26.txt, non lette), costo scheda,
clienti medi. Nessun verdetto di mercato.

## Candidate "nuove" solo annotate (non approfondite, non verificate)
TurboQuant (compressione cache KV, molti plugin vLLM gratis già su PyPI), TransMLA (GQA→MLA, NeurIPS 2025),
DFloat11/ECF8 (compressione senza perdita dei pesi), MoE con esperti su RAM CPU (KTransformers, blog LMSYS 2/12/2026
"paged experts"), Tensormesh (cache KV, 20 M$). Solo risultati di ricerca, pagine non lette.
