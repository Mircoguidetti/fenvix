BEGIN { e=3400000/715278; d=8045050*0.317/567;
printf "abbattimento esterno per dimesso (EUR)  = %.2f\n", e;
printf "dimissioni per casa di cura (media)     = %.0f\n", d;
printf "abbattimento per casa di cura (EUR/anno) = %.0f\n", d*e;
printf "tutte le 567 (M EUR/anno)               = %.2f\n", d*e*567/1e6 }
