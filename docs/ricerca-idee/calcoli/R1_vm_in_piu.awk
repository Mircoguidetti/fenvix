# Secondo modo: conta le VM da 4 GB in piu' (intere) invece dei GB.
BEGIN { dram=512; prezzo=5.99
  split("0.25 0.30 0.35", f, " ")
  for (i=1;i<=3;i++) { vm_base=int(dram/4); vm_new=int(dram/(4*(1-f[i]))); extra=vm_new-vm_base
    printf "quota fredda %.0f%%: VM %d -> %d (+%d), ricavo in piu' %.0f EUR/anno per host\n", f[i]*100, vm_base, vm_new, extra, extra*prezzo*12 } }
