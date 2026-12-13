#!/bin/sh
# Metodo 2, scritto a parte (non legge dati.json), con DATI DI PARTENZA DIVERSI dal metodo 1:
# - Hetzner: il prezzo MENSILE (86,49 EUR) diviso per i giorni del mese, invece del prezzo orario;
# - AWS: il prezzo orario della seconda fonte (DoiT, 0,2016 $/h) invece di Vantage (0,202 $/h).
# Conti per giorno invece che per ora. Se un prezzo letto fosse sbagliato, i due metodi darebbero numeri diversi.
awk 'BEGIN {
  split("7 14", giorni, " ")
  for (i = 1; i <= 2; i++) {
    g = giorni[i]
    het = (86.49 + 0.50) / (730 / 24) * g                       # server + IPv4, quota giornaliera del mese, EUR
    aws = ((0.2016 + 0.005) * 24 + 0.08 * 160 / (730 / 24)) * g  # istanza + IPv4 + disco, USD
    printf "%2d giorni: Hetzner %6.2f EUR   AWS %6.2f USD\n", g, het, aws
  }
}'
