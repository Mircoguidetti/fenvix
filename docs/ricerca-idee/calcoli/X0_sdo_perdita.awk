BEGIN { e=3400000/715278; d=8045050*0.28/567;
printf "abbattimento esterno per dimesso (EUR)  = %.2f\n", e;
printf "dimissioni per casa di cura (media)     = %.0f\n", d;
printf "abbattimento per casa di cura (EUR/anno) = %.0f\n", d*e;
printf "tutte le 567 (M EUR/anno)               = %.2f\n", d*e*567/1e6;
printf "spostato in tutto (interni+esterni) per casa di cura (EUR/anno) = %.0f\n", d*(3400000+7300000)/715278;
printf "ore di codifica per casa di cura a 5 e 45 min/SDO = %.0f - %.0f\n", d*5/60, d*45/60;
split("0.278 0.367", q, " "); for (i=1;i<=2;i++) printf "abbattimento legato alla codifica, quota %.3f (EUR/anno per casa di cura) = %.0f\n", q[i], d*e*q[i] }
