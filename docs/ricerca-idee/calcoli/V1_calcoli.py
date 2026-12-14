"""Calcoli del tema V1 (cosa e' gratis nei cloud). Dati copiati dalle fonti indicate.
Ogni conto e' fatto in due modi indipendenti."""
from fractions import Fraction as F

# 1) Sovrapprezzo EKS Auto Mode sull'EC2 [fonte: V1006-eks-prezzi, esempio 4]
ec2 = [0.306, 0.612, 0.344, 0.172]        # $/ora istanze
auto = [0.03672, 0.07344, 0.04128, 0.02064]  # $/ora fee Auto Mode
a = sum(auto) / sum(ec2)                                  # modo 1: totali
b = sum(F(str(x)) / F(str(y)) for x, y in zip(auto, ec2)) / 4  # modo 2: media dei rapporti per istanza
print(f"Auto Mode / EC2: totali={a:.4f}  media rapporti={float(b):.4f}")

# 2) Sconto Spot di GKE Autopilot (pod general purpose, Iowa) [fonte: V1002-gke-prezzi]
vcpu, vcpu_spot = 0.0445, 0.0133
mem, mem_spot = 0.0049225, 0.0014767
print(f"Sconto spot vCPU={1-vcpu_spot/vcpu:.3f} mem={1-mem_spot/mem:.3f}")
print(f"  verifica: vCPU spot = {vcpu*(1-0.7011):.4f} (atteso 0.0133)")

# 3) Prezzo Cast AI via Marketplace citato da CloudBolt [fonte: V1009]: $0.00694/CPU/ora
h = 0.00694
print(f"Cast AI metered: {h*730:.2f} $/CPU/mese (730h)  ;  {h*24*365/12:.2f} (anno/12)")

# 4) Esempio GKE free tier [fonte: V1002]: 0.10 $/h * 744h
print(f"Free tier GKE: {0.10*744:.2f} $  (atteso 74.40)  ; {F(1,10)*744}")
