#!/bin/sh
# Secondo modo: prezzo del tipo personalizzato E2 (4 vCPU + 16 GiB), calcolato con awk, 2 nodi, 336 ore.
awk 'BEGIN{h=0.02290217*4+0.003069707*16; printf "nodo personalizzato %.4f USD/h; 2 nodi x 336 h = %.2f USD (atteso poco sopra il calcolo principale)\n", h, 2*h*336}'
