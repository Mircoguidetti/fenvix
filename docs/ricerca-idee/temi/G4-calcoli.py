# Calcoli del file G4-metodi-diversi.md. Dati copiati dalle pagine (ID tra parentesi).
# Cosa si conta: rapporti tra numeri di agenti ammessi, e "volte meno memoria" da una riduzione percentuale.
from fractions import Fraction as F
import math
agenti = {  # G4001 Ambar, agenti ammessi per server
 'SWE: Ambar/TMO+TPP': (965, 703), 'SWE: Ambar/Ambar-unaware': (965, 844),
 'SWE: Ambar-unaware/Baseline': (844, 163), 'SWE: Ambar/Baseline': (965, 163),
 'DABStep: Ambar/TMO+TPP': (965, 921), 'DABStep: Ambar/Ambar-unaware': (965, 939),
 'GKE: suspend/microVM (G4022)': (274, 61), 'GKE: suspend/AgentSandbox (G4022)': (274, 88),
 'K8s swap runc (G4016)': (768, 512),
}
riduzioni = {  # percentuale di memoria tolta
 'AgentZip Rollout (G4003)': 88.55, 'zswap Rollout': 48.66, 'KSM+zswap Rollout': 51.24,
 'AgentZip GAF': 64.29, 'zswap GAF': 4.86, 'KSM+zswap GAF': 21.25,
 'Tide OpenCode (G4007)': 45.3, 'DSec pmem picco (G4012)': 40.2,
}
print('Rapporti (modo 1: divisione; modo 2: frazione esatta e exp(log)):')
for k,(a,b) in agenti.items():
    r1=a/b; r2=float(F(a,b)); r3=math.exp(math.log(a)-math.log(b))
    assert abs(r1-r2)<1e-12 and abs(r1-r3)<1e-9
    print(f'  {k}: {r1:.3f}x  (+{(r1-1)*100:.1f}%)')
print('Volte meno memoria = 1/(1-p) (modo 2: 100/(100-p) con frazioni):')
for k,p in riduzioni.items():
    m1=1/(1-p/100); m2=float(F(100)/(F(100)-F(str(p))))
    assert abs(m1-m2)<1e-9
    print(f'  {k}: -{p}% = {m1:.2f}x meno')
