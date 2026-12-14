BEGIN{
 printf "Italia ambulatori+lab privati accreditati 2023 ~ %d\n", 9121*.597+0.5
 split("Lazio 783 .71|Campania 1485 .828|Puglia 799 .55|Sicilia 1483 .771", R, "|")
 for(i=1;i<=4;i++){ split(R[i],x," "); n=int(x[2]*x[3]+0.5); printf "  %s %d\n", x[1], n; s+=n }
 printf "Lazio+Campania+Puglia+Sicilia ~ %d\n", s
 c=int(440*.58+0.5); a=int(c*.55+0.5); printf "Calabria privati accreditati ~ %d integrati ~ %d non integrati ~ %d\n", c, a, c-a
 printf "Sicilia quota qualita annua ~ euro %d\n", 0.5*(323906600-6000000-1400000-1200000)
}
