# Secondo modo per il punto 4 di conta.py (conti piccoli). Uso: awk -f piccoli.awk
BEGIN { print "flusso 64 core:", 54+144+2004, "s e", 54+298.4+2359, "s"
        printf "64 core / 1 core: %.1f - %.1f volte\n", 2004/168.1, 2359/168.1
        print "Positron 16 Tbps a 2 GHz:", 16000/2, "bit per ciclo" }
