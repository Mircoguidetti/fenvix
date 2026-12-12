# Converte i prezzi RAM copiati dalle pagine ufficiali in $/GiB-ora (o GB-ora come scritto dal venditore).
# Metodo 1: prezzo al secondo * 3600. Metodo 2 (indipendente): prezzo mensile o esempio del venditore / ore.
per_second = {
 "E2B (GiB-s)": 0.0000045,
 "Modal Sandbox (GiB-s)": 0.00000667,
 "Modal Function (GiB-s)": 0.00000222,
 "Cloudflare Containers (GiB-s)": 0.0000025,
 "Fly Machines extra RAM (GB-s)": 2.316e-6,
 "Blaxel sandbox (GB-s, CPU incluso)": 0.0000115,
 "Runloop (GB-s)": 0.000007,
 "Lambda MicroVMs (GB-s)": 0.0000036667,
 "GitHub Copilot cloud sandbox (GiB-s)": 0.000003,
}
for k,v in per_second.items():
    print(f"{k:40s} {v*3600:.5f} $/unit-h")
print("--- controllo indipendente ---")
# Daytona pubblica 0.0162/h: deve coincidere con E2B 0.0000045*3600
print("Daytona dichiarato 0.0162 vs E2B calcolato", round(0.0000045*3600,5))
# Fly: $6.00/GB/mese per RAM aggiuntiva, 30 giorni = 720 h
print("Fly 6.00/720 =", round(6.00/720,5), "vs", round(2.316e-6*3600,5))
# Lambda MicroVMs esempio AWS: 13.5M s * 2 GB * prezzo = $99.00
print("Lambda: 99.00/(13.5e6*2) =", 99.00/(13.5e6*2), "per GB-s")
# Runloop pagina: 0.0252 /GB-hr
print("Runloop dichiarato 0.0252 vs", round(0.000007*3600,5))
# Modal pagina sandbox 3x Functions
print("Modal sandbox/function ratio", round(0.00000667/0.00000222,2))
# Vercel: esempio 'AI code validation' 5 min, 4 GB -> $0.0071 a 0.0212/GB-h
print("Vercel check 4*5/60*0.0212 =", round(4*5/60*0.0212,4))
# DigitalOcean: 2 vCPU/4 GiB = 0.078/h = 2*0.022 + 4*0.0085
print("DO check", 2*0.022+4*0.0085)
