#!/usr/bin/env python3
"""W3 - Quanto spende gia' un fornitore di hosting per host, in software e in RAM.
Cosa si conta: (A) host VPS KVM 2 socket 512 GB: licenze annue (Proxmox, Virtualizor, SolusVM)
contro costo annuo della RAM; (B) server di hosting condiviso con 200 account: cPanel + CloudLinux +
LiteSpeed contro costo annuo della RAM (128 GB); (C) costo per account; (D) ricavi impliciti
CloudLinux e WebPros (solo ordine di grandezza, NON un dato).
Fonti: Q3001 Proxmox (120/370/550/1100 EUR per socket/anno); Q3004 Virtualizor 95-195 $/anno nodo;
Q3005 SolusVM 132,50/anno nodo; W3012/W3013 cPanel 2026 Premier 69,99 $ + 0,49 $/account oltre 100;
Q3003 CloudLinux illimitato 13-18 $/mese; W3031 LiteSpeed Web Host Essential 36 $, Professional 46 $;
O2012 RAM: 64 GB DDR5 "more than EUR 3,000" (=> ~47 EUR/GB) e opzione OVH +96 GB = 134 EUR/mese;
W3022 server Namecheap fino a 128 GB; W3024 CloudLinux 600.000+ server; W3006 WebPros 815k licenze;
W3032 Plesk VPS 15,57 $/mese annuale, sconti partner fino al 45%. Cambio 1 EUR = 1,1836 $ (K2005).
"""
USD = 1 / 1.1836  # EUR per USD
VITA = 5  # anni di ammortamento della RAM (ipotesi)
EUR_GB_ACQ = 3000 / 64  # O2012
EUR_GB_MESE_OVH = 134 / 96  # O2012, opzione 32->128 GB

def ram_anno_acq(gb):
    return gb * EUR_GB_ACQ / VITA

def ram_anno_affitto(gb):
    return gb * EUR_GB_MESE_OVH * 12

print("== A. Host VPS KVM, 2 socket, 512 GB ==")
sw = {
    "Proxmox Community (2 socket)": 2 * 120,
    "Proxmox Premium (2 socket)": 2 * 1100,
    "Virtualizor (min)": 95 * USD,
    "Virtualizor (max)": 195 * USD,
    "SolusVM": 132.50 * USD,
}
ra, rf = ram_anno_acq(512), ram_anno_affitto(512)
print(f"RAM 512 GB: acquisto {512*EUR_GB_ACQ:,.0f} EUR -> {ra:,.0f} EUR/anno in {VITA} anni; a prezzo d'affitto OVH {rf:,.0f} EUR/anno")
for k, v in sw.items():
    print(f"  {k:32s} {v:8,.0f} EUR/anno = {100*v/ra:5.1f}% della RAM (acquisto), {100*v/rf:5.1f}% (affitto)")

print("== B. Server hosting condiviso, 200 account, 128 GB ==")
cp = (69.99 + 100 * 0.49) * 12
cl = (13 * 12, 18 * 12)
ls = (36 * 12, 46 * 12)
lo = (cp + cl[0] + ls[0]) * USD
hi = (cp + cl[1] + ls[1]) * USD
ra2, rf2 = ram_anno_acq(128), ram_anno_affitto(128)
print(f"cPanel {cp*USD:,.0f} EUR/anno; CloudLinux {cl[0]*USD:,.0f}-{cl[1]*USD:,.0f}; LiteSpeed {ls[0]*USD:,.0f}-{ls[1]*USD:,.0f}")
print(f"Software totale {lo:,.0f}-{hi:,.0f} EUR/anno; RAM 128 GB {ra2:,.0f} EUR/anno (acquisto) o {rf2:,.0f} (affitto)")
print(f"Software / RAM: {100*lo/ra2:.0f}-{100*hi/ra2:.0f}% (acquisto), {100*lo/rf2:.0f}-{100*hi/rf2:.0f}% (affitto)")

print("== C. Per account (200 account su 128 GB) ==")
gb_acc = 128 / 200
print(f"RAM per account {gb_acc:.2f} GB -> {gb_acc*EUR_GB_ACQ/(VITA*12):.2f} EUR/mese (acquisto), {gb_acc*EUR_GB_MESE_OVH:.2f} EUR/mese (affitto)")
print(f"cPanel per account oltre il 100esimo: {0.49*USD:.2f} EUR/mese; software totale per account {lo/200/12:.2f}-{hi/200/12:.2f} EUR/mese")

print("== D. Ricavi impliciti (ordine di grandezza, deduzione) ==")
cl_lo, cl_hi = 600_000 * 4 * 12, 600_000 * 18 * 12
print(f"CloudLinux: 600k server x 4-18 $/mese = {cl_lo/1e6:,.1f}-{cl_hi/1e6:,.1f} M$/anno (tetto: non tutti i server pagano tutti i prodotti)")
wp_lo = 815_000 * 15.57 * 0.55 * 12
wp_hi = 815_000 * 69.99 * 12
print(f"WebPros: 815k licenze x 8,56-69,99 $/mese = {wp_lo/1e6:,.0f}-{wp_hi/1e6:,.0f} M$/anno; prezzo 2019 fino a 1.500 M$ = {1500e6/wp_hi:.1f}-{1500e6/wp_lo:.1f} volte")
