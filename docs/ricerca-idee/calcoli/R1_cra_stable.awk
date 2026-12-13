# R1 (giro 13), secondo modo del calcolo R1_cra_stable.py, scritto da capo in awk.
# Passo 1: date delle release dall'indice kernel.org (R1003). Passo 2: conta commit e titoli in area NXP.
# Uso: awk -f R1_cra_stable.awk R1003-kernel-v6-index.txt  (legge i ChangeLog da /tmp/r1_data/cl con getline)
BEGIN { split("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec", M, " "); for (i=1;i<=12;i++) mon[M[i]]=sprintf("%02d",i)
  pat = "^(arm64: dts: (imx|freescale)|ARM: dts: (imx|nxp)|clk: imx|pinctrl: imx|drm/imx|drm/bridge: (imx|fsl|nwl|samsung-dsim)|drm/etnaviv|net: (fec|stmmac: imx|enetc|dsa: sja1105)|net: ethernet: freescale|mmc: sdhci-esdhc-imx|spi: (imx|fsl)|i2c: imx|serial: (imx|fsl_lpuart)|tty: serial: (imx|fsl_lpuart)|ASoC: (fsl|imx)|dmaengine: (imx|fsl)|usb: (chipidea|dwc3: imx|cdns3)|media: (imx|nxp|amphion|mxc)|remoteproc: imx|rpmsg: imx|firmware: imx|soc: imx|soc: fsl|PCI: (imx|dwc: imx)|thermal.*imx|pmdomain: imx|irqchip.*imx|gpio: (mxc|vf610)|can: flexcan|crypto: caam|mailbox: imx|nvmem: imx|phy: (freescale|fsl)|bus: imx|watchdog: imx|iio: adc: imx|regulator: pca9450|mtd: rawnand: gpmi)" }
prev ~ /^linux-6\.(6|12)\.[0-9]+\.tar\.xz$/ {
  split($1, d, "-"); iso = d[3] "-" mon[d[2]] "-" d[1]
  if (iso >= "2025-12-01" && iso <= "2026-11-30") { v = prev; sub(/^linux-/, "", v); sub(/\.tar\.xz$/, "", v)
    br = v; sub(/\.[0-9]+$/, "", br); nrel[br]++; list[br] = list[br] " " v
    # giorni dall'epoca per gli intervalli
    t = mktime(d[3] " " mon[d[2]] " " d[1] " 12 0 0"); if (!(br in first) || t < first[br]) first[br] = t; if (t > last[br]) last[br] = t }
}
{ prev = $0 }
END {
  print "ramo release giorni_medi commit commit_area_NXP quota_NXP"
  for (br in nrel) { n = split(list[br], vs, " "); c = 0; x = 0
    for (i = 1; i <= n; i++) { f = "/tmp/r1_data/cl/ChangeLog-" vs[i]; state = 0
      while ((getline line < f) > 0) {
        if (line ~ /^commit [0-9a-f]+$/ && length(line) == 47) { c++; state = 1; continue }
        if (state == 1 && line ~ /^Date:/) { state = 2; continue }
        if (state == 2 && line ~ /^[ \t]*$/) continue
        if (state == 2) { s = line; sub(/^[ \t]+/, "", s); if (tolower(s) ~ tolower(pat)) x++; state = 0 } }
      close(f) }
    printf "%s %d %.1f %d %d %.2f%%\n", br, nrel[br], (last[br]-first[br])/86400/(nrel[br]-1), c, x, 100*x/c }
}
