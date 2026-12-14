#!/usr/bin/env python3
"""Q5 - Valore per cliente dell'idea Spark (motore veloce acceso solo dove il risultato e' identico).

COSA VENDIAMO E A CHI: un servizio che fa girare i lavori Spark anche con un motore open source piu' veloce
(Gluten/Velox o DataFusion Comet), confronta i risultati e usa il motore veloce solo dove il risultato e'
identico; lo compra chi gestisce Spark da solo (EMR su EC2/EKS, Dataproc, Kubernetes, server propri), non chi usa
Databricks. Pilot a prezzo fisso, poi il 25% delle ore macchina risparmiate.

COSA SI CONTA: solo la spesa di CALCOLO (macchine + tariffa EMR) dei lavori Spark di un'azienda e la parte che
sparisce se una quota dei lavori gira piu' veloce. NON si contano: storage S3, rete, persone, Databricks (escluso
dalla riga sopra), ricavi di Databricks.

Formula (modo 1): risparmio = spesa * quota_accelerata * (1 - 1/speedup); a noi = 25% del risparmio.
Ogni numero letto ha la fonte accanto. Le IPOTESI sono scritte come tali. Secondo modo: Q5_spark_valore.awk.
"""

# --- Prezzi per vCPU-ora (fonte: blog AWS EMR 7.1 e 7.12, stessa istanza r5d.4xlarge, 16 vCPU) -------------
EC2_R5D_4XL = 1.152    # $/ora [Q5042, Q5041]
EMR_R5D_4XL = 0.27     # $/ora tariffa EMR in piu' [Q5042, Q5041]
VCPU = 16              # vCPU di r5d.4xlarge [Q5041, Q5042]
p_ec2 = EC2_R5D_4XL / VCPU
p_emr = (EC2_R5D_4XL + EMR_R5D_4XL) / VCPU
ORE_ANNO = 24 * 365
print("P1. prezzo vCPU-ora solo EC2 r5d.4xlarge: %.6f $" % p_ec2)
print("P2. prezzo vCPU-ora EC2+EMR r5d.4xlarge: %.6f $" % p_emr)
print("P3. sovrapprezzo EMR sulle macchine: %.1f%%" % (100 * EMR_R5D_4XL / EC2_R5D_4XL))

# --- Spesa annua per segmento: dai casi letti ------------------------------------------------------------------
# M1: compagnia aerea USA (caso Onehouse, venditore): 3,8 M core-ore/anno risparmiate = 60% di risparmio [Q5012]
#     -> core-ore di partenza = 3,8M / 0,60 (deduzione: risparmio % applicato alle core-ore).
m1_coreh = 3.8e6 / 0.60
# M2: esempio Acceldata, cluster Spark da 1.000 core, 24.000 core-ore/giorno [Q5008] (esempio del venditore).
m2_coreh = 24000 * 365
# M3: fintech quotata (caso Onehouse): 800.000 $/anno risparmiati, tempi -45% [Q5012]
#     IPOTESI: risparmio di costo = 45% -> spesa = 800k / 0,45.
m3_spesa = 800000 / 0.45
# G1: SF Technology: >10.000 core CPU risparmiati con Gluten, rapporto CPU circa 50% [Q5002]
#     IPOTESI: core di partenza = 10.000 / 0,5; prezzo cloud EC2 (SF puo' avere server propri: non verificato).
g1_core = 10000 / 0.5
# G2: Onehouse: utenti che spendono "tens of millions of dollars a year" per le pipeline [Q5013] -> 10 M$ minimo.
g2_spesa = 10e6

seg = [
    ("M1 aerea (Onehouse), EC2", m1_coreh * p_ec2),
    ("M1 aerea (Onehouse), EC2+EMR", m1_coreh * p_emr),
    ("M2 1000 core (Acceldata), EC2", m2_coreh * p_ec2),
    ("M2 1000 core (Acceldata), EC2+EMR", m2_coreh * p_emr),
    ("M3 fintech (Onehouse), IPOTESI 45%", m3_spesa),
    ("G1 SF Tech 20000 core, EC2", g1_core * ORE_ANNO * p_ec2),
    ("G2 Onehouse decine di M$ (minimo)", g2_spesa),
]
print("S0. core-ore/anno M1 = %.0f, M2 = %.0f, G1 = %.0f" % (m1_coreh, m2_coreh, g1_core * ORE_ANNO))
for nome, sp in seg:
    print("S. %s: spesa %.0f $/anno" % (nome, sp))

# Controllo incrociato M2: Acceldata dichiara 150-300 k$/anno risparmiati passando da 24.000 a 12.000-16.000
# core-ore/giorno [Q5008]. Prezzo implicito per core-ora:
for risp_k, ore_meno in ((150e3, 8000), (300e3, 12000)):
    print("X1. Acceldata: %.0f $ / (%d core-ore/giorno * 365) = %.4f $/core-ora" % (risp_k, ore_meno, risp_k / (ore_meno * 365)))

# --- Accelerazione e quota accelerabile --------------------------------------------------------------------
SPEED = (1.57, 1.63)   # Comet 1.0 e Gluten 1.6 su TPC-DS 3TB contro Spark open source (AWS Labs) [Q5038, Q1038]
QUOTA = (0.5, 0.9)     # IPOTESI: quota delle ore che resta identica e piu' veloce (stessa del tema Q1)
FEE = 0.25             # nostra quota del risparmio (regola del modello di vendita)
for s in SPEED:
    print("A1. speedup %.2f -> ore risparmiate sul lavoro accelerato %.2f%%" % (s, 100 * (1 - 1 / s)))

print("V. valore per cliente: segmento | quota | speedup | risparmio $/anno | a noi 25% $/anno")
for nome, sp in seg:
    for q in QUOTA:
        for s in SPEED:
            r = sp * q * (1 - 1 / s)
            print("V. %s | %.0f%% | %.2f | %.0f | %.0f" % (nome, 100 * q, s, r, FEE * r))

# --- Confronto con chi gia' vende la velocita' -------------------------------------------------------------
# Google Lightning Engine sui cluster: 0,0025 $/vCPU-ora [Q1025]. Nostra fee per vCPU-ora di partenza:
for q in QUOTA:
    for s in SPEED:
        f = FEE * p_ec2 * q * (1 - 1 / s)
        print("C1. nostra fee per vCPU-ora di partenza (EC2), quota %.0f%%, speedup %.2f: %.5f $ = %.2f volte Lightning" % (100 * q, s, f, f / 0.0025))
# Google serverless: premium 0,089 contro 0,06 $/DCU-ora [Q1025] -> speedup minimo per risparmiare:
print("C2. Dataproc serverless premium/standard = %.4f" % (0.089 / 0.06))
# Databricks su Azure, esempio ufficiale Jobs Compute: VM 598 $ + DBU 600 $ [Q5018]; Photon 2,9X DBU [Q5018,
# scritto per le pipeline Lakeflow Classic; per Jobs Compute NON verificato].
vm, dbu, mult = 598.0, 600.0, 2.9
print("C3. Photon (IPOTESI 2,9X anche su Jobs): costo orario x %.4f -> speedup minimo %.4f" % ((vm + dbu * mult) / (vm + dbu), (vm + dbu * mult) / (vm + dbu)))
# DataPelago su AWS Marketplace: contratto di 1 mese 100.000 $ [Q5014] -> su 12 mesi:
print("C4. DataPelago listino Marketplace: %.0f $/anno (quantita' di vCPU-ore inclusa non scritta)" % (100000 * 12))
# AWS: runtime EMR 7.1 4,5x piu' veloce di Spark 3.5.1, costo job 6,54 $ contro 18,29 $ [Q5042]
print("C5. EMR 7.1 contro Spark 3.5.1 (AWS, TPC-DS 3TB): costo %.4f volte, tempo 0,51 h contro 1,76 h = %.4f x" % (18.29 / 6.54, 1.76 / 0.51))
# Rapporto tra speedup dichiarato da AWS per il suo runtime e speedup misurato per Gluten (setup diversi!)
# Attenzione: la tabella di Q5042 da' 1,76/0,51 = 3,45x di tempo, non 4,5x come scritto nel testo (incoerenza della fonte).
print("C6. tempo: 4,5 / 1,63 = %.4f ; 3,451 / 1,63 = %.4f ; costo: 2,797 / 1,63 = %.4f (setup diversi: solo indicazione)" % (4.5 / 1.63, (1.76 / 0.51) / 1.63, (18.29 / 6.54) / 1.63))

# --- Quanti clienti possibili (solo indicazione) -----------------------------------------------------------
# Aziende che usano EMR: 3.525 (Enlyft) [Q5021], 9.660 (Sumble) [Q5023], 9.813 (6sense) [Q5020].
# Databricks: >20.000 organizzazioni, >1.000 sopra 1 M$/anno [Q5024] -> quota = 1000/20000.
quota_1m = 1000 / 20000
print("N0. quota clienti Databricks sopra 1 M$/anno: %.2f%%" % (100 * quota_1m))
for nome, n in (("EMR Enlyft", 3525), ("EMR Sumble", 9660), ("EMR 6sense", 9813), ("Dataproc 6sense", 2648), ("Cloudera 6sense", 8677)):
    print("N. %s: %d aziende -> se vale la stessa quota (IPOTESI): %.0f sopra 1 M$/anno" % (nome, n, n * quota_1m))
