"""Calcoli del memo gVisor contro Firecracker per la CI (modo 1: Python).
Cosa vendiamo e a chi: minuti di runner Linux per GitHub Actions (come Blacksmith), a organizzazioni che pagano i runner.
Ogni numero fuori da questa riga non conta.
"""
# 1) Memoria risparmiata per job [GV001 r.25,31,41: 5 / 13 / 54 MiB, sandbox FERME, guest FC da 512 MiB]
fc, gv = 54, 13
job_mib = 8 * 1024            # job da 2 vCPU di Blacksmith = 8 GB [W4006 r.46] (GB letti come GiB: differenza <8%)
risp = fc - gv
print(f"1) risparmio per job: {risp} MiB = {risp/job_mib:.2%} della RAM venduta per job da 2 vCPU")
for usata in (2048, 4096, 8192):
    print(f"   se il job usa davvero {usata} MiB: densita' RAM {(usata+fc)/(usata+gv):.3f}x")

# 2) Blacksmith non sovraccarica la CPU: 2.500 vCPU di picco -> 'circa 80 macchine' da 32 vCPU [W4017 r.61,64]
print(f"2) 2500/32 = {2500/32:.1f} macchine (Blacksmith dice 'around 80') -> circa 1 vCPU venduta = 1 vCPU fisica")

# 3) Rallentamento di gVisor sulle build (dati Google): ABSL nativo 21.744, Systrap 33.277 [grafico GV003]
abs_nat, abs_sys = 21744, 33277
print(f"3) build ABSL Systrap 2023: +{abs_sys/abs_nat-1:.1%}; con rootfs overlay: overhead ~42% -> ~22% [grafico GV005]")
# DigitalOcean [GV001 r.102]: fork/exec 1,6 -> 19,9 s; 20.000 file 2,0 -> 4,2 s; git clone 0,59 -> 2,9 s; CPU 6,5 -> 6,6
for nome, a, b in (("fork/exec x2000", 1.6, 19.9), ("20.000 file", 2.0, 4.2), ("git clone 2.000 file", 0.59, 2.9), ("ciclo CPU", 6.5, 6.6)):
    print(f"   DO {nome:22s} {b/a:5.2f}x")

# 4) Effetto sui job completati per macchina, se la CPU e' il limite (punto 2)
for ov in (0.10, 0.22, 0.53, 1.00):
    print(f"4) se gVisor allunga il job del {ov:.0%}: job completati per macchina x{1/(1+ov):.3f}")

# 5) Tetto del vantaggio di prezzo: margine lordo di Blacksmith per utilizzo [W4017 r.73-76]
for u, m in ((0.10, 0.35), (0.20, 0.70), (0.35, 0.85)):
    costo = 1 - m
    print(f"5) utilizzo {u:.0%}: margine {m:.0%}, costo {costo:.0%} del prezzo; con densita' 2x il costo scende a {costo/2:.1%}"
          f" -> sconto massimo a pari margine {costo/2:.1%} del prezzo")

# 6) Prezzi dei concorrenti per 2 vCPU al minuto [W4 scheda r.70, 94]
bs, ubi = 0.004, 0.00125
print(f"6) Blacksmith/Ubicloud = {bs/ubi:.1f}x (Blacksmith: microVM Firecracker [W4009 r.56]; Ubicloud: 'virtual machines' [W4028 r.133])")

# 7) Quota di job che su gVisor serve configurazione speciale o riserva (campione, analisi_campione.py)
n, diff, repo_d, repo_n = 5785, 886, 107, 185
print(f"7) job Linux 'difficili' {diff}/{n} = {diff/n:.1%}; repo con almeno uno {repo_d}/{repo_n} = {repo_d/repo_n:.1%}")

# 8) Memoria sotto carico (non da ferma): stesso nodo, Chrome headless [G1041 r.866-875]
kata, gvis = 40, 80
print(f"8) pod per nodo senza swap: gVisor {gvis} / Kata {kata} = {gvis/kata:.1f}x (Kata, non Firecracker; Chrome, non build)")

# 9) Costo della prova A su server fisico Hetzner AX42 [W4042 r.186-192]: 0,1586 EUR/ora + 49 EUR una tantum, IVA esclusa, tetto 99 EUR/mese
for ore in (24, 48, 72):
    print(f"9) prova di {ore} ore: {min(ore*0.1586, 99)+49:.2f} EUR + IVA")
