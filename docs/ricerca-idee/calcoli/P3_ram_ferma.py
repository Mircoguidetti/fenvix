# P3: quanto costa la RAM ferma nelle sandbox e quanto vale liberarla nelle attese del modello dentro il turno.
# Cosa si conta: costo orario della memoria per una sandbox da 4 GiB, ai listini pubblici; quota attese modello 15-26% del tempo acceso (lab/exp8-tracce/RISULTATI.md).
# Fonti listini: E2B P3007, Vercel P3022, Cloudflare/Modal/Sprites P3008, Blaxel P3031 (per secondo), GitHub G2042 (per secondo).
GIB = 4
tariffe = {  # dollari per GiB-ora (Vercel e Blaxel sono GB, trattati uguali: differenza 7%, segnata nella scheda)
    "E2B": 0.0162, "Vercel": 0.0212, "Cloudflare": 0.009, "Modal": 0.024,
    "Fly Sprites (memoria usata)": 0.021875, "Blaxel (attiva)": 0.0000115 * 3600, "GitHub": 0.000003 * 3600,
}
for nome, t in tariffe.items():
    ora = t * GIB
    print(f"{nome:30s} memoria 4 GiB/ora ${ora:.4f}  attese modello 15%: ${ora*0.15:.4f}  26%: ${ora*0.26:.4f}  per 1000 sandbox-ora accese al mese 730h, 26%: ${ora*0.26*730*1000:,.0f}")
# Controllo esempio Vercel P3022: 5 min, 2 vCPU al 10%, 4 GB
cpu = 0.128 * 2 * 0.10 * 5 / 60
mem = 0.0212 * 4 * 5 / 60
print(f"Vercel esempio: CPU ${cpu:.4f} memoria ${mem:.4f} quota memoria {mem/(cpu+mem):.1%}")
# E2B: pausa ~4 s per GiB (P3017), ripresa ~1 s
print(f"E2B pausa+ripresa sandbox 4 GiB: {4*GIB+1} s")
# Google P3003: 16 nodi senza parcheggio contro 9 con overcommit
print(f"Google nodi: risparmio {(16-9)/16:.1%}")
