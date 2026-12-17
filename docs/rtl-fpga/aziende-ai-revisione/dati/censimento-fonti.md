# Censimento aziende di chip AI: fonti (dati al 2026-12-17)

Cosa si conta: aziende che progettano chip per l'AI (acceleratori, chip per l'inferenza e l'addestramento, SoC AI, core IP AI, chip fotonici o analogici, chip di interconnessione per l'AI), in tutto il mondo. Solo fonti pubbliche.

File dati: `censimento.csv` (stessa cartella) (169 righe, separatore `;`). Ho aggiunto una colonna finale `nota` per i dubbi e le fonti in contraddizione.

## 1. Liste e mappe di mercato usate

| Fonte | URL | Data | Quante aziende |
|---|---|---|---|
| ValueAdd VC, "The Silicon Wars: 43 Private AI Chip Startups" | https://valueaddvc.com/ai-chip-startups | lista statica 2026-06-30, cifre al 2026-11-14 | Dice 43. Il testo ne nomina solo 20 con dati, più 3 escluse (Groq, Enfabrica, Astera Labs) |
| newmarketpitch, "Most valuable AI chip startups (49 Startups)" | https://newmarketpitch.com/blogs/news/ai-chip-top-startups-valuation | 2026-12-08 | 49 (per paese: USA 19, Cina 14, UK 4, Corea 4, altri) |
| newmarketpitch, "AI Chip Funding Tracker (100+ deals)" | https://newmarketpitch.com/blogs/news/ai-chip-list-deals | 2026-12-07 | 119 round, 56 startup distinte |
| newmarketpitch, "Edge AI startups (149 Startups)" | https://newmarketpitch.com/blogs/news/edge-ai-top-startups-fundraising | 2026-12-08 | 149 startup edge AI, di cui 16 nella tabella chip dedicata. Quante delle 149 facciano chip non è detto |
| newmarketpitch, "AI chip: top startups" | https://newmarketpitch.com/blogs/news/ai-chip-top-startups | 2026-10-21 | 10 sfidanti principali, nessun totale |
| AIMultiple, "30+ AI chip makers" | https://aimultiple.com/accelerated-computing | 2026-10-13 | 34 numerate + circa 8 cinesi ed edge |
| GitHub basicmi/AI-Chip (lista di Shan Tang) | https://github.com/basicmi/AI-Chip | nessuna data (© 2026) | 77 (7 produttori di IC, 11 big tech, 6 fornitori IP, 53 startup) |
| GitHub gglin001/AIChips | https://github.com/gglin001/AIChips | n | 14 |
| MIT Lincoln Lab, survey LAICS (arXiv 2510.20931) | https://arxiv.org/html/2510.20931v1 | 2025-10 | 50 aziende, 127 acceleratori |
| Tom's Hardware, i chip ASIC custom delle big tech | https://www.tomshardware.com/tech-industry/semiconductors/custom-ai-asics-examined-from-broadcom-to-mtia | 2026-05-21 | 10 programmi |
| Tom's Hardware, produttori cinesi di GPU verso l'IPO | https://www.tomshardware.com/pc-components/gpus/blacklisted-chinese-gpu-makers-line-up-to-file-for-ipos-as-us-sanctions-and-trade-war-take-toll-on-ai-hardware-market | 2025-06-25 | 7 cinesi |
| Hurun China Top 50 AI (via Jiemian) | https://en.jiemian.com/article/13904948.html | 2026-01-19 | 7 aziende di chip nominate |
| Sifted, mappa dei chip europei | https://sifted.eu/articles/europes-chips-startups-mapped-113-companies-building-the-hardware-behind-ai/ | 2026-11-11 | 113 startup europee di chip (tutti i chip per l'AI, non solo acceleratori). Il testo era illeggibile, quindi non ho potuto separare gli acceleratori |
| damnang, "Inference chip architecture map" | https://www.damnang.com/p/the-inference-chip-architecture-map | 2026-07-01 | 10 startup + Nvidia |
| Crunchbase News, finanziamenti alle startup di chip nel 2026 | https://news.crunchbase.com/semiconductors-and-5g/chip-startup-funding-2026-cerebras-matx-ayar-labs-ipos-nvda/ | 2026-06-10 | Circa $10,7 mld alle startup di semiconduttori nel 2026 fino al 10 giugno |
| Wikipedia "AI accelerator" | https://en.wikipedia.org/wiki/AI_accelerator | n | Nessuna lista di aziende, solo circa 13 nomi |

Per i singoli dati ho usato anche notizie e comunicati stampa: l'URL è nella riga del CSV.

Fonti non leggibili: The Information (a pagamento), Omdia (a pagamento), CB Insights e Tracxn (errore del sito), Digitimes (accesso bloccato).

## 2. Totali pubblicati di aziende di chip AI (RIPORTATI, non verificati da me)

Tutti vengono da Jon Peddie Research (JPR), una sola società di analisi. I numeri cambiano tra un trimestre e l'altro.

| Totale | Data | Fonte |
|---|---|---|
| RIPORTATO: **121** aziende che fanno o annunciano processori AI (95 startup e 26 società quotate). Paesi: USA almeno 59 (di cui 42 in California), Cina 14 | 2025-08-25 | https://www.jonpeddie.com/?p=50110 e The Register https://tollbit.theregister.com/2025/08/27/100_ai_chip_companies |
| RIPORTATO: **138** aziende di processori AI in 18 paesi, circa il 64% private | senza data (2025) | https://www.computer.org/publications/tech-news/community-voices/ai-processor-landscape |
| RIPORTATO: **146** aziende indipendenti di processori AI a fine 2025. Più di 100 startup, 21 acquisizioni o fallimenti, $28 mld investiti, 6 aziende con oltre $1 mld | 2026-01-28 | Electronic Design https://www.electronicdesign.com/technologies/embedded/article/55353724/is-it-make-or-break-time-for-ai-processor-startups |
| RIPORTATO: **135** aziende (36 quotate e 99 startup). JPR prevede che entro il 2030 ne restino circa 25 | Q1 2026 | heise https://heise.de/-11248595 |
| RIPORTATO: 113 startup europee di chip, non solo chip AI | 2026-11-11 | Sifted (sopra) |

Non ho trovato un conteggio indipendente da JPR con un numero esplicito di aziende di chip AI nel mondo. Tracxn e CB Insights pubblicano conteggi, ma le loro pagine non si sono caricate.

## 3. Chip digitali in generale (aziende fabless e di progettazione di chip)

| Numero | Anno | Fonte | Note |
|---|---|---|---|
| Cina: **3.901** aziende di progettazione di chip (+7,6%) | 2025 | TechNode https://technode.com/2025/12/01/chinas-chip-design-progress-in-2025-positive-signs-but-some-old-problems/ | La pagina non dice chi ha presentato le cifre (nomina ICCAD solo come fiera visitata dall'autore), né Wei Shaojun né la CSIA (l'associazione cinese dei semiconduttori) |
| Cina: **3.626** (2024) e **3.451** (2023) | 2024 | TechNode https://technode.com/2024/12/17/chinas-chip-design-progress-in-2024/ | stessa origine |
| Cina: **831** aziende con fatturato sopra 100 milioni di yuan (731 nel 2024). Fatturato del settore 835,73 mld yuan (+29,4%) | 2025 | C114, da Wei Shaojun a ICCAD 2025 https://m.c114.com.cn/w16-1300706.html | attribuzione a Wei confermata solo per queste cifre |
| Cina: **1.380** aziende di progettazione di chip | 2017 | Statista (PwC/Tencent) https://statista.com/statistics/548606/china-semiconductor-industry-integrated-circuit-design-enterprises | |
| Cina 2026: il numero di aziende **non trovato**. Sina riporta vendite 2026 sopra 1.500 mld yuan (+89%) | 2026-11-19 | https://finance.sina.cn/tech/2026-11-19/detail-inizfuni1042945.d.html | Non è chiaro chi lo dica. Le ricerche si sono fermate al limite del budget |
| RISC-V International: **oltre 4.000 membri in 70 paesi** | 2023-11-07 | https://riscv.org/?p=83993 | I membri includono persone e università, non solo aziende di chip. Il rapporto annuale 2025 dà solo +17 nuovi membri, senza totale: https://riscv.org/wp-content/uploads/2026/01/RISC-V-Annual-Report-2025.pdf |
| RISC-V: più di 900 membri, di cui 215 organizzazioni | 2020-12-08 | https://www.hpcwire.com/off-the-wire/risc-v-international-reports-another-strong-year-of-growth-with-new-technical-milestones-educational-programs-risc-v-adoption-and-more/ | |
| USA: numero di aziende fabless **non trovato** | | SIA https://www.semiconductors.org/wp-content/uploads/2023/06/SIA-U.S.-Leadership-in-Chip-Design-2-pager-12_6_23.pdf | Dà solo quote di fatturato, nessun conteggio |
| Mondo, GSA: **non trovato** | | | Statista ha una pagina sulle aziende fabless nel mondo, ma è a pagamento |
| Europa: **non trovato** il numero di aziende di progettazione. Solo le 113 startup di chip di Sifted | | | |
| Taiwan: **non trovato** | | | |

## 4. Limiti

- Il budget di ricerca web (200 ricerche per turno, condiviso) è finito prima della fine. Non ho fatto ricerche dedicate su Hygon, Black Sesame, Sophgo, Intellifusion, Zhaoxin e Kunlun. Per questo **Hygon, Black Sesame, Sophgo e Intellifusion non sono nel CSV**, anche se sono aziende cinesi di chip AI note. Vanno aggiunte con una fonte.
- Molte righe vengono solo dalle liste basicmi e LAICS. Hanno stato e fase `n` (aziende vecchie o con stato attuale non verificato). Alcune possono essere chiuse.
- Le cifre raccolte vengono soprattutto da newmarketpitch e valueaddvc, aggregatori non ufficiali. Dove le fonti si contraddicono è scritto nella nota (Etched, SambaNova, Positron, Axelera, NextSilicon, Blaize).
- L'anno di fondazione è riempito solo dove una fonte letta lo dava. Il resto è `n`.
