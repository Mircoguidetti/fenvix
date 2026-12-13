# Valore del risparmio (exp10): fonti e limiti

**Cosa vendiamo e a chi:** liberare la RAM delle sandbox degli agenti AI mentre aspettano (il modello o l'utente), ad aziende che fanno girare quelle sandbox sui propri server. Si conta solo la RAM prenotata per le sandbox.

## Fonti pubbliche (lette il 13/12/2026)
- Prezzi AWS EC2 on-demand, us-east-1, Linux: https://aws.amazon.com/ec2/pricing/on-demand/ — c7i.2xlarge 0,357 $/h, m7i.2xlarge 0,403 $/h, r7i.2xlarge 0,529 $/h.
- Listino Daytona: https://www.daytona.io/pricing — 0,0504 $/vCPU-h, 0,0162 $/GiB-h.
- Listino E2B: https://e2b.dev/pricing — 0,000014 $/vCPU-s, 0,0000045 $/GiB-s (= 0,0162 $/GiB-h); sandbox base 512 MiB, code interpreter 2 GiB.
- Giro d'affari di Daytona, 100 M$ annui: dichiarazione del CEO (3/11/2026). Non certificata; l'URL esatto non l'ho salvato: da ritrovare prima di citarlo fuori.

## Ipotesi (non dati)
- Sandbox da 1 vCPU e 2 GiB (variante 0,5 GiB).
- Tutto il giro d'affari viene da sandbox a listino (gonfia il numero di sandbox: chi ha sconti ne ha di più, chi vende altro ne ha di meno).
- La RAM è il limite del server. Se il limite è la CPU (sandbox piccole), il risparmio sparisce: il metodo 2 lo mostra.

## Come si rifà
`python3 valore.py K S RSS_FENVIXD_MIB CPU_PER_SANDBOX` con K e S dal giro 2 della prova 6. Metodo 1 (lineare) e metodo 2 (server interi con limite di CPU). Il metodo 2 non è del tutto indipendente (stessi prezzi e stesso numero di sandbox): lo dice la revisione.
