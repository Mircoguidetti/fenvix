#!/usr/bin/env python3
"""S3 (giro 4, risposta al rilievo G3-A1) - Dalle medie misurate DENTRO una VM KVM da FluidMem (ICDCS 2020) al
tempo di un solo page fault remoto e al "tempo di rete" X, per confrontarlo con la lettura del disco D.
Uso: python3 -I S3_fluidmem_vm.py (uscita in S3_fluidmem_vm.out). METODO 1: formula chiusa.

Cosa vendiamo e a chi: software per provider KVM medi che presta la RAM ferma di un server alle VM di un altro.
Cosa si conta: SOLO latenze (us) per pagina da 4 KiB. Nessun numero di mercato.

Dati [R8001]:
  medie di accesso alle pagine dentro la VM, pmbench, 4 GB letti/scritti a caso, 1 GB in DRAM locale
  [R8001 r.353-371]; figura 4 [R8001 r.402, r.434]:
    FluidMem DRAM 24,84 | FluidMem RAMCloud 24,87 | FluidMem Memcached 65,79
    Swap DRAM 26,34     | Swap NVMeoF 41,73        | Swap SSD 106,56
  trasporto [R8001 r.321-327]: RAMCloud e NVMeoF su InfiniBand NATIVO (kernel-bypass / RDMA);
    Memcached su IP-su-InfiniBand a 40 Gb/s, cioe' TCP DEL KERNEL su schede InfiniBand.
  quota servita dalla DRAM locale: "slightly over 25%" [R8001 r.452-454] (1 GB su 4 GB).
IPOTESI: quota locale f = 0,25 (sensibilita' 0,30); tempo di un accesso locale L_loc da 0 a 10 us (la fonte:
  "less than 10 us" [R8001 r.452]). Giro 5 (rilievo G4-M1): f = 0 e' ESCLUSO dalla fonte ("slightly over 25%"):
  la colonna f = 0 resta stampata solo per confronto con il giro 4, non e' un limite basso.
  ATTENZIONE (G4-M1): la differenza "X" e' il ritardo che RESTA VISIBILE nel percorso FluidMem, che sovrappone
  letture e scritture asincrone ("asynchronous optimizations effectively hide network latency" [R8001 r.445-448]);
  non e' il tempo per portare 4 KiB. Prova: per RAMCloud la stessa sottrazione da' 0,0 us, mentre la lettura
  sincrona da RAMCloud misurata a parte e' READ_PAGE 15,62 us di media [R8001 Tabella I, r.438-449; "waiting (10 us)" r.270-271].
Giro 5 (rilievo G4-B5): con lo swap la DRAM della VM (1 GB) contiene anche il sistema operativo, circa 300 MB
  al boot [R8001 r.496-499], mentre FluidMem toglie dalla DRAM le pagine del kernel non usate [R8001 r.511-514]:
  quota locale dello swap stimata f_swap = (1 - 0,3) / 4 = 0,175 (IPOTESI: tutto il resto della DRAM va a pmbench).
Formula: media = f x L_loc + (1 - f) x L_rem  ->  L_rem = (media - f x L_loc) / (1 - f).
Differenze nello STESSO banco (stessa VM, stesso software, stesso f e L_loc, quindi L_loc si cancella):
  X_tcp_kernel = L_rem(FluidMem Memcached) - L_rem(FluidMem DRAM)   (rete + server memcached, TCP del kernel)
  X_ib         = L_rem(FluidMem RAMCloud)  - L_rem(FluidMem DRAM)   (InfiniBand nativo)
  X_nvmeof     = L_rem(Swap NVMeoF)        - L_rem(Swap DRAM)       (RDMA verso DRAM remota)
  D_ssd        = L_rem(Swap SSD)           - L_rem(Swap DRAM)       (lettura del SSD locale, modello non detto)
"""
MEDIE = {
    "FluidMem DRAM": 24.84, "FluidMem RAMCloud (IB nativo)": 24.87, "FluidMem Memcached (TCP kernel, IPoIB)": 65.79,
    "Swap DRAM": 26.34, "Swap NVMeoF (RDMA)": 41.73, "Swap SSD": 106.56,
}


def l_rem(media, f, l_loc):
    return (media - f * l_loc) / (1.0 - f)


print("Tempo di un page fault REMOTO dentro la VM (us), L_rem = (media - f*L_loc)/(1-f)")
casi = [(0.0, 0.0), (0.25, 0.0), (0.25, 10.0), (0.30, 0.0), (0.30, 10.0)]
print(f"{'configurazione':40s}" + "".join(f"  f={f:.2f},L={l:4.1f}" for f, l in casi))
for nome, m in MEDIE.items():
    print(f"{nome:40s}" + "".join(f"  {l_rem(m, f, l):14.1f}" for f, l in casi))
print()
print("Differenze nello stesso banco (non dipendono da L_loc):")
for f in (0.0, 0.25, 0.30):
    g = lambda n: l_rem(MEDIE[n], f, 0.0)
    xt = g("FluidMem Memcached (TCP kernel, IPoIB)") - g("FluidMem DRAM")
    xi = g("FluidMem RAMCloud (IB nativo)") - g("FluidMem DRAM")
    xn = g("Swap NVMeoF (RDMA)") - g("Swap DRAM")
    ds = g("Swap SSD") - g("Swap DRAM")
    print(f"  f={f:.2f}: X_tcp_kernel={xt:5.1f}  X_ib={xi:4.1f}  X_nvmeof={xn:5.1f}  D_ssd={ds:6.1f}"
          f"  -> X_tcp_kernel < D_ssd: {'si' if xt < ds else 'no'}")
print()
print("(f = 0,00: escluso dalla fonte, R8001 r.452-454; stampato solo per confronto con il giro 4)")
print("Lettura sincrona da RAMCloud misurata [R8001 Tabella I]: READ_PAGE 15.62 us; X_ib dalla sottrazione:",
      f"{l_rem(MEDIE['FluidMem RAMCloud (IB nativo)'], 0.25, 0) - l_rem(MEDIE['FluidMem DRAM'], 0.25, 0):.1f} us",
      "-> la sottrazione misura il ritardo visibile, non la rete")
print()
print("Confronto diretto nella stessa VM (f=0,25, L_loc 0-10 us):")
for a, b in (("FluidMem Memcached (TCP kernel, IPoIB)", "Swap SSD"),
             ("FluidMem Memcached (TCP kernel, IPoIB)", "Swap NVMeoF (RDMA)")):
    ra = [l_rem(MEDIE[a], 0.25, l) for l in (10.0, 0.0)]
    rb = [l_rem(MEDIE[b], 0.25, l) for l in (10.0, 0.0)]
    print(f"  {a}: {ra[0]:.1f}-{ra[1]:.1f}  contro  {b}: {rb[0]:.1f}-{rb[1]:.1f}")
print()
print("Rilievo G4-B5: swap con quota locale piu' bassa (f_swap = (1 - 0,3)/4), FluidMem con f = 0,25-0,30:")
fs = (1.0 - 0.3) / 4.0
for b in ("Swap SSD", "Swap NVMeoF (RDMA)"):
    print(f"  {b}: f_swap={fs:.3f}: {l_rem(MEDIE[b], fs, 10.0):.1f}-{l_rem(MEDIE[b], fs, 0.0):.1f} us per fault remoto")
ra = [l_rem(MEDIE["FluidMem Memcached (TCP kernel, IPoIB)"], f, l) for f, l in ((0.25, 10.0), (0.30, 0.0))]
print(f"  FluidMem Memcached (TCP kernel), f 0,25-0,30: {min(ra):.1f}-{max(ra):.1f} us per fault remoto")
