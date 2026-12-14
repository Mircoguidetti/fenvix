#!/usr/bin/env python3
"""Calcoli del memo angolo-servito-male-14-12 (fonti AN). Rifatti in AN_calcoli.awk in modo indipendente.
Cosa si conta: costi e prezzi per minuto di GPU per CI; niente stime di mercato."""
EUR_USD = 1.0754          # BCE 14/12/2026 [AN067]
ORE_MESE = 730            # convenzione: 365*24/12
# §1 Hetzner GEX63: RTX PRO 6000 Max-Q 96 GB, 999 €/mese + 999 € attivazione [AN028]; 4 fette MIG 1g.24gb [AN069]
gex63_eur = 999 + 999 / 24                 # attivazione divisa su 24 mesi
gex63_usd = gex63_eur * EUR_USD
min_mese = ORE_MESE * 60
gpu_min = gex63_usd / min_mese             # $/min GPU intera al 100% d'uso
fetta_min = gpu_min / 4                    # $/min per fetta MIG da 24 GB al 100% d'uso
print("§1 GEX63 $/mese (attivazione su 24 mesi): %.2f" % gex63_usd)
print("§1 GPU intera $/min al 100%%: %.5f ; fetta 24 GB $/min al 100%%: %.5f" % (gpu_min, fetta_min))
prezzi = [  # (nome, $/min, fonte)
    ("GitHub T4 16GB Linux", 0.052, "AN004"),
    ("StarSling RTX 5090 32GB", 0.03022, "AN018"),
    ("StarSling RTX PRO 6000 96GB", 0.06422, "AN018"),
    ("machine.dev A10G 24GB spot", 0.01324, "AN017"),
    ("machine.dev 24GB spot (L4)", 0.00795, "AN017"),
    ("RunsOn T4 spot (solo AWS, + licenza)", 0.0037, "AN015"),
]
print("§2 uso minimo per andare in pari vendendo una fetta da 24 GB allo stesso prezzo del concorrente:")
for n, p, f in prezzi:
    print("   %-38s %.5f $/min -> pareggio al %.1f%% d'uso [%s]" % (n, p, 100 * fetta_min / p, f))
print("§2b GPU intera RTX PRO 6000 venduta al prezzo StarSling: pareggio al %.1f%% d'uso" % (100 * gpu_min / 0.06422))
# §3 vLLM: 13 milioni di minuti di job a giugno 2026 [AN021]; solo illustrazione, non tutti i minuti sono GPU
m = 13_000_000
print("§3 vLLM 13 M min/mese: se fossero tutti al prezzo T4 GitHub = %.0f $/mese; al prezzo T4G spot machine.dev (0,0036) = %.0f $/mese"
      % (m * 0.052, m * 0.0036))
# §4 Pydantic: costo CI aprile-settembre 2026 [AN029]
print("§4 Pydantic costo CI ago/giu = %.2f volte; minuti set/ago = %.2f volte" % (18200 / 3990, 1617654 / 1230264))
# §5 Blacksmith: 50 M$ ARR (stima Sacra, luglio 2026) / 10.000 aziende (ottobre 2026) [AN002, AN001]
print("§5 Blacksmith ricavo medio per azienda: %.0f $/anno (date diverse, stima)" % (50e6 / 10000))
# §6 (giro 3 del revisore) Hetzner GEX45: RTX PRO 4000 SFF 24 GB, 770 TOPS, 214 €/mese + 209 € attivazione [AN028 r.170-195]
#     contro una fetta MIG 1/4 di GEX63 (RTX PRO 6000 Max-Q, 3511 TOPS [AN028 r.287-288]).
gex45_min = (214 + 209 / 24) * EUR_USD / min_mese
print("§6 GEX45 intera 24 GB $/min al 100%%: %.5f ; fetta GEX63 24 GB: %.5f ; la fetta costa %.0f%% in più"
      % (gex45_min, fetta_min, 100 * (fetta_min / gex45_min - 1)))
print("§6 $/min per 1000 TOPS: GEX45 %.6f ; fetta GEX63 (3511/4 TOPS) %.6f" % (gex45_min / 0.770, fetta_min / (3.511 / 4)))
# §7 machine.dev RTX 6000 96 GB spot 0,01614 $/min [AN017 r.210-213]
md6000 = 0.01614
print("§7 GPU intera 96 GB al prezzo machine.dev RTX 6000: pareggio al %.1f%% d'uso; 24 GB equivalenti machine.dev %.5f $/min contro nostra fetta %.5f"
      % (100 * gpu_min / md6000, md6000 / 4, fetta_min))
print("§7 GEX45 venduta al prezzo machine.dev A10G 24 GB: pareggio al %.1f%%; al prezzo L4: %.1f%%"
      % (100 * gex45_min / 0.01324, 100 * gex45_min / 0.00795))
