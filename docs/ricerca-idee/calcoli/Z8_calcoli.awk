# Rifatto in modo indipendente (awk): stessi ingressi, conti scritti a mano in altro modo.
function m(a1,m1,a2,m2){ return a2*12+m2-(a1*12+m1) }
BEGIN{
 print "§1 mesi CodeRabbit fondazione->100M$: " m(2023,4,2026,10) "-" m(2023,1,2026,11)
 printf "   crescita 15->25: x%.2f ; 25->100: x%.2f ; ARR/cliente: %d $\n", 25/15, 100/25, 100000000/20000
 printf "§2 minimo self-hosted: %d $ (24) / %d $ (30)\n", 500*24*12, 500*30*12
 t=0; for(i=0;i<131246;i++) t+=1.19
 printf "§3 Cloudflare token 30gg (somma ciclo): %.0f $ ; anno: %.0f $ ; per MR: %.2f $\n", t, t/30*365, t/48095
 printf "   a 1 $: %d $ ; a 1,55 $: %.0f $\n", 131246*1, 131246*1.55
 printf "   Uber: %.0f ore/sett ; anni-persona da 1500 h: %.1f\n", 10000*10/60, 1500*52/2000
 printf "§4 GitLab SM: %.1f M$ (da 32%% SaaS) ; %.1f M$ (70%%)\n", 955-955*0.32, 955*7/10
 print "§5 Qodo 2023->ott2026: " m(2023,12,2026,10) "-" m(2023,1,2026,10) " mesi ; Gerrit: " m(2025,9,2026,8) " ; Greptile v3->v5: " m(2025,9,2026,8) " ; Graphite: " m(2021,1,2025,12)
 print "§6 Bitbucket DC fino al 28/3/2029: " m(2026,12,2029,3) " mesi"
}
