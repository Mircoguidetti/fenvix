# Secondo modo: prezzo per singolo core, poi moltiplicato.
BEGIN {
  e = 15123/2; s = 3945/2
  for (c=16; c<=32; c+=16) printf "%d core: Ent=%.0f Std=%.0f diff=%.0f\n", c, c*e, c*s, c*(e-s)
  pagati = 0; for (i=1;i<=72;i++) pagati++     # conteggio esplicito dei core fatturati
  printf "VMware: pagati %d, usabili 8, inutili %d\n", pagati, pagati-8
}
