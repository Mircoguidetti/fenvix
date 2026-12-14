BEGIN{
 A=4.5+2.5; printf "A spesa danni alla persona RC auto 2025: %.1f mld EUR\n", A
 split("0.3 0.5 0.7",q," ")
 for(i=1;i<=3;i++){printf "B quota assistita %d%%: compensi assistenza %d-%d mln EUR/anno\n", q[i]*100, A*q[i]*0.10*1000+0.5, A*q[i]*0.20*1000+0.5}
 ca=20000*52; printf "C EvenUp ricavi per studio: %d $/anno; casi/anno %d; ricavo per caso %d $\n", 150e6/2000, ca, 150e6/ca+0.5
 printf "D Docsy minimo %d EUR/anno; Lexroom ARR per cliente %d EUR/anno\n", 72*12, 23e6/20000
 printf "E micro +%.2f%% ; TUN punto base +%.2f%%\n", (988.45/963.40-1)*100, (2656.80/2612.40-1)*100
 printf "F Taddia pratiche per sede: %d/anno\n", 30000/100
 for(o=3;o<=6;o+=3) printf "G sede con 300 pratiche, %d ore a 40 EUR/h: %d EUR/anno\n", o, 300*o*40
}
