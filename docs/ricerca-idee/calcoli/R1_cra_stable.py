#!/usr/bin/env python3
"""R1 (giro 13): quante release stable e quanti commit arrivano in un anno sui rami 6.6 e 6.12,
e quanti di questi toccano aree dove i BSP NXP i.MX hanno patch proprie (stima del rischio di conflitto).

Dati: indice https://cdn.kernel.org/pub/linux/kernel/v6.x/ (fonte R1003, date dei tarball) e i file
ChangeLog-6.x.y della stessa cartella scaricati in /tmp/r1_data/cl (scaricati il 13/12/2026, non salvati nel
repo perché pesano 53 MB; si riscaricano con lo stesso URL).
Finestra: 1/12/2025 - 30/11/2026 (la stessa del calcolo O3).
Uso: python3 -I R1_cra_stable.py /tmp/r1_data
"""
import datetime, os, re, sys

base = sys.argv[1] if len(sys.argv) > 1 else "/tmp/r1_data"
IDX = "/home/user/fenvix/docs/ricerca-idee/fonti/R1003-kernel-v6-index.txt"
W0, W1 = datetime.date(2025, 12, 1), datetime.date(2026, 11, 30)

# Aree con patch NXP (prefissi del titolo del commit). Elenco scelto da me [deduzione]: driver e DT
# dei SoC i.MX che il BSP NXP modifica. È una stima del rischio, non una misura dei conflitti.
NXP = re.compile(r"^(arm64: dts: (imx|freescale)|ARM: dts: (imx|nxp)|arm64: dts: freescale|"
                 r"clk: imx|pinctrl: imx|drm/imx|drm/bridge: (imx|fsl|nwl|samsung-dsim)|drm/etnaviv|"
                 r"net: (fec|stmmac: imx|enetc|dsa: sja1105)|net: ethernet: freescale|mmc: sdhci-esdhc-imx|"
                 r"spi: (imx|fsl)|i2c: imx|serial: (imx|fsl_lpuart)|tty: serial: (imx|fsl_lpuart)|"
                 r"ASoC: (fsl|imx)|dmaengine: (imx|fsl)|usb: (chipidea|dwc3: imx|cdns3)|media: (imx|nxp|amphion|mxc)|"
                 r"remoteproc: imx|rpmsg: imx|firmware: imx|soc: imx|soc: fsl|PCI: (imx|dwc: imx)|"
                 r"thermal.*imx|pmdomain: imx|irqchip.*imx|gpio: (mxc|vf610)|can: flexcan|"
                 r"crypto: caam|mailbox: imx|nvmem: imx|phy: (freescale|fsl)|bus: imx|watchdog: imx|"
                 r"iio: adc: imx|regulator: pca9450|mtd: rawnand: gpmi)", re.I)

rel = {}
lines = open(IDX).read().split("\n")
for i, l in enumerate(lines):
    m = re.fullmatch(r"linux-(6\.(?:6|12))\.(\d+)\.tar\.xz", l)
    if m:
        d = datetime.datetime.strptime(lines[i + 1].split()[0], "%d-%b-%Y").date()
        if W0 <= d <= W1:
            rel.setdefault(m.group(1), []).append((int(m.group(2)), d))

print("ramo  release_nella_finestra  prima  ultima  giorni_medi_tra_release  commit  commit_area_NXP  quota_NXP")
for br in ("6.6", "6.12"):
    rs = sorted(rel[br])
    days = [(rs[i + 1][1] - rs[i][1]).days for i in range(len(rs) - 1)]
    ncom = nnxp = 0
    for n, _ in rs:
        f = os.path.join(base, "cl", f"ChangeLog-{br}.{n}")
        txt = open(f, errors="replace").read().split("\n")
        for j, l in enumerate(txt):
            if re.fullmatch(r"commit [0-9a-f]{40}", l):
                ncom += 1
                # titolo: prima riga non vuota dopo Date:
                k = j + 1
                while k < len(txt) and not txt[k].startswith("Date:"):
                    k += 1
                k += 1
                while k < len(txt) and txt[k].strip() == "":
                    k += 1
                if k < len(txt) and NXP.search(txt[k].strip()):
                    nnxp += 1
    print(f"{br:5} {len(rs):4} {rs[0][0]}..{rs[-1][0]} {sum(days)/len(days):6.1f} {ncom:7} {nnxp:6} {100*nnxp/ncom:6.2f}%")
