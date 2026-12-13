# N1 - Verifica sul testo legale e ricalcolo del calcolo CBAM di M5 (giro 9).
# Cosa si conta: certificati CBAM per tonnellata e costo in euro per un importatore italiano,
# percorso "valori predefiniti" contro percorso "emissioni effettive verificate".
# Formula (Reg. es. (UE) 2025/2620, allegato, eq. 1, 2, 6; fonte N1002):
#   certificati/t = max(0, SEE - CBAMfactor * CSCF * BM)
#   predefinito: SEE = valore predefinito * (1 + maggiorazione), BM = colonna B del percorso del paese
#   effettivo:   SEE = emissioni dirette verificate (acciaio: solo dirette), BM = colonna A del processo
#                + massa del precursore * colonna A del precursore (billetta EAF, rotta E)
# Dati letti sul testo legale:
#   tondo per c.a. 7214 20 00, Turchia: predefinito 2,310; tabella 2026/2027/2028+: 2,541/2,772/3,003; rotta (C)  [N1001 r.91186]
#   India 4,270; Cina 3,169; Ucraina 2,397 (stesso codice, rotta C)  [N1001]
#   benchmark 7214 20 00: colonna A 0,038; colonna B (C) 1,364, (E) 0,066  [N1002 r.1756-1761]
#   billetta 7207 11 14: colonna A (E) 0,065  [N1002 r.1110-1117]
#   clinker grigio "altri paesi" (la Turchia ha un trattino): 1,410 (tabella 1,551/1,692/1,833), BM A e B 0,666  [N1001 r.108553; N1002]
#   fattore CBAM 0,975 (2026), 0,95 (2027), 0,515 (2030) legge in vigore; 0,59 (2030) proposta COM(2026)616  [N1009, N1015]
#   CSCF = 1 per il 2026 [N1010]; 1 per 2026-2030 secondo M5046 (dec. es. 2026/1862, testo non letto)
#   prezzo certificato: Q3 2026 82,32 (ufficiale) [N1012]; Q4 2026 in corso 86,37 [N1022]
# IPOTESI (segnate): emissioni dirette effettive dell'acciaieria EAF turca e = 0,10-0,50 t/t (non trovato un dato
#   verificato per impianto); massa billetta per t di tondo m = 1,00-1,05; clinker 0,88 = dato dell'associazione [N1020].
P_Q3 = 82.32
CSCF = 1.0
fact = {2026: 0.975, 2027: 0.95, 2030: 0.515}
mark = {2026: 0.10, 2027: 0.20, 2030: 0.30}

def cert_def(dv, bm, y, f=None):
    f = fact[y] if f is None else f
    return max(0.0, dv * (1 + mark[y]) - f * CSCF * bm)

def cert_act(e, y, m=1.0, f=None):
    f = fact[y] if f is None else f
    sefa = f * CSCF * (0.038 + m * 0.065)
    return max(0.0, e - sefa)

print("1) Controllo dei numeri di M5 (tondo turco 7214 20 00, P=82,32)")
for y in (2026, 2027, 2030):
    print(f"  {y}: predefinito {cert_def(2.310,1.364,y):.4f} cert/t = {cert_def(2.310,1.364,y)*P_Q3:.2f} EUR/t")

print("2) Percorso effettivo, risparmio per t (P=82,32), m=1,00 e m=1,05")
for y in (2026, 2027, 2030):
    for e in (0.10, 0.30, 0.50):
        for m in (1.00, 1.05):
            s = (cert_def(2.310,1.364,y) - cert_act(e,y,m)) * P_Q3
            print(f"  {y} e={e:.2f} m={m:.2f}: effettivo {cert_act(e,y,m)*P_Q3:6.2f} EUR/t, risparmio {s:6.2f} EUR/t")

print("3) 2030 con la proposta COM(2026)616 (fattore 0,59 invece di 0,515), e=0,30")
for f in (0.515, 0.59):
    d = cert_def(2.310,1.364,2030,f)*P_Q3; a = cert_act(0.30,2030,1.0,f)*P_Q3
    print(f"  fattore {f}: predefinito {d:.2f}, effettivo {a:.2f}, risparmio {d-a:.2f} EUR/t")

print("4) Altri paesi, tondo 7214 20 00, 2027, P=82,32 (predefinito, EUR/t)")
for paese, dv in (("Turchia",2.310),("Ucraina",2.397),("Cina",3.169),("India",4.270)):
    print(f"  {paese}: {cert_def(dv,1.364,2027)*P_Q3:.2f}")

print("5) Clinker grigio dalla Turchia (valore 'altri paesi'), EUR/t")
for y in (2026, 2027):
    d = max(0, 1.410*(1+mark[y]) - fact[y]*0.666)*P_Q3
    a = max(0, 0.88 - fact[y]*0.666)*P_Q3
    print(f"  {y}: predefinito {d:.2f}, effettivo(0,88) {a:.2f}, risparmio {d-a:.2f}")

print("6) Sensibilita al prezzo, tondo turco 2027, e=0,30, m=1")
for P in (70.0, 82.32, 86.37, 100.0):
    s = (cert_def(2.310,1.364,2027) - cert_act(0.30,2027)) * P
    print(f"  P={P:.2f}: risparmio {s:.2f} EUR/t")

print("7) Cliente tipo 5.000 t/anno di tondo turco, 2027, e=0,30, P=82,32: quanto e' nostro")
s_t = (cert_def(2.310,1.364,2027) - cert_act(0.30,2027)) * P_Q3
for q_anyway in (0.0, 0.5, 0.8):
    inc = s_t * 5000 * (1 - q_anyway)
    print(f"  quota di dati verificati che arriva comunque {q_anyway:.0%}: risparmio nostro {inc:,.0f} EUR; quota 15% {0.15*inc:,.0f}; 20% {0.20*inc:,.0f}")
