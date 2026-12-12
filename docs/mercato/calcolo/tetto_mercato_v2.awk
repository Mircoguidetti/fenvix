BEGIN {
  R=520e6; a=0.72; f=0.175; L=0.40
  u = R*0.55*0.75*a*f; printf "M1a %.2f M$, L per 10M$ %.0f%%\n", u*L/1e6, 100*10e6/u
  split("0.25 0.40 0.77", q, " "); for (i=1;i<=3;i++) printf "M1b q=%s %.2f M$\n", q[i], R*q[i]*a*L*f/1e6
  h = 120e6/(2*0.0504+0.5*0.0162); printf "M2 vita %.1f min, GiBh %.2f mld, %.2f / %.2f M$\n", h/(33e6*365)*60, h*0.5/1e9, h*0.5*a*L*0.0078*(R/120e6)*f/1e6, h*0.5*a*L*0.0162*(R/120e6)*f/1e6
  printf "B DeepSeek %.2f M$\n", 380e3*8760*a*L*0.0078*f/1e6
}
