# Converte i prezzi pubblici in $ per GiB-ora di RAM (metodo 1) e verifica con metodo 2 (mensile/730 o per-secondo*3600).
GB_PER_GIB = 1.073741824
H_MONTH = 730
EUR_USD = 1.18  # cambio indicativo, NON verificato da fonte ufficiale (vedi report)
rows = []
# metodo 1: per-secondo * 3600 ; metodo 2: indicato direttamente o ricostruito diversamente
rows.append(("E2B", 0.0000045*3600, 0.0000360/8*3600, "GiB"))
rows.append(("Modal sandbox", 0.00000667*3600, 0.00000222*3*3600, "GiB"))
rows.append(("Blaxel (GB)", 0.0000115*3600*GB_PER_GIB, 0.0414*GB_PER_GIB, "GiB"))
rows.append(("Cloudflare Containers", 0.0000025*3600, 0.0000025*3600*24*30/720, "GiB"))
rows.append(("Daytona", 0.0162, 0.0162, "GiB"))
rows.append(("Vercel Sandbox (GB)", 0.0212*GB_PER_GIB, 0.0212*GB_PER_GIB, "GiB"))
rows.append(("Runloop (GB)", 0.0252*GB_PER_GIB, 0.0252*GB_PER_GIB, "GiB"))
rows.append(("Northflank (GB)", 0.00833*GB_PER_GIB, 0.00833*GB_PER_GIB, "GiB"))
rows.append(("AgentCore Runtime v2 x86 (GB)", 0.0199*GB_PER_GIB, 0.0199*GB_PER_GIB, "GiB"))
rows.append(("AgentCore Code Interpreter (GB)", 0.00945*GB_PER_GIB, 0.00945*GB_PER_GIB, "GiB"))
rows.append(("Fly Machines (GB, ~$5/30d)", 5/(30*24)*GB_PER_GIB, 5/720*GB_PER_GIB, "GiB"))
# EC2: assegna tutto il prezzo alla RAM (limite superiore) e, metodo 2, sottrae vCPU stimata dalla differenza r7i vs m7i
r7i, m7i = 0.1323, 0.1008  # 2 vCPU, 16 GiB vs 2 vCPU, 8 GiB
ram_from_diff = (r7i-m7i)/8   # 8 GiB extra a parita' di vCPU
rows.append(("EC2 r7i.large tutto-RAM (limite sup.)", r7i/16, ram_from_diff, "GiB"))
rows.append(("EC2 m7i.large tutto-RAM (limite sup.)", m7i/8, ram_from_diff, "GiB"))
# Hetzner: gradino upgrade 64 GB DDR5 ECC = 119 EUR/mese ; AX162 614 EUR/128 GB (tutto-RAM, limite sup.)
rows.append(("Hetzner upgrade 64GB (EUR->$)", 119/64/H_MONTH*EUR_USD*GB_PER_GIB, 140/64/H_MONTH*GB_PER_GIB, "GiB"))
rows.append(("Hetzner AX162 tutto-RAM (EUR->$)", 614/128/H_MONTH*EUR_USD*GB_PER_GIB, 0.9840/128*EUR_USD*GB_PER_GIB, "GiB"))
print(f"{'fornitore':45s} {'metodo1 $/GiB-h':>16s} {'metodo2':>10s}")
for n,a,b,u in rows:
    print(f"{n:45s} {a:16.5f} {b:10.5f}")
print()
# E2B: ritmo di avvii da numeri cumulativi
print("E2B avvii/giorno (Ott->~Nov, 1 mld in ~30 gg):", 1e9/30)
print("E2B avvii/giorno (Giu->Ott, 1 mld in ~120 gg):", 1e9/120)
# Modal sandbox run-rate
print("Modal sandbox / totale:", 300/1000)
# RapidNative: costo sandbox stimato per sessione
print("RapidNative ore 2vCPU/4GB su E2B per $11,900:", 11900/(2*0.0504+4*0.0162))
