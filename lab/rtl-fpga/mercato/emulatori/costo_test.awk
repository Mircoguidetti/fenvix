# Secondo modo per costo_test.py: costo dello stesso test, emulatore / noi (stessi ingressi, riscritti)
BEGIN {
  oa = 365*24
  noi[1]=15.84; nm[1]="solo f2"
  noi[2]=15.84+23; nm[2]="f2 + prezzo medio 23"
  for (i=1;i<=2;i++) {
    printf "%s: emulatore/noi per test, solo software = %.2f-%.2f\n", nm[i], (2e6/oa)/50.4/noi[i], (5e6/oa)/21.6/noi[i]
    printf "%s: emulatore/noi per test, software+hardware = %.2f-%.2f\n", nm[i], (2e6/oa + 2.5e6/(7*oa))/50.4/noi[i], (5e6/oa + 50e6/(5*oa))/21.6/noi[i]
  }
}
