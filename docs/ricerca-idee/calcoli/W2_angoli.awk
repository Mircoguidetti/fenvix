# W2 - secondo modo indipendente: tutto per GB di memoria logica in piu', poi moltiplicato.
# Stesse fonti di W2_angoli.py (J1016, W2050/W2051/W2053, J1048, W2049, W2013, W2038); stesse IPOTESI.
BEGIN {
  ram = 40.89; gb = 3*256; anni = 3
  # NVMe: 1,6 TB ~ 128 GB di DRAM per host -> per GB logico aggiunto (256 GB per host) = 128/256 GB di DRAM
  nvme_gb = ram * 128 / 256
  printf "A) per GB logico in piu' (768 GB, 3 anni)\n"
  printf "  DRAM: %.2f $/GB -> %.0f $\n", ram, ram*gb
  n = split("135 190 350", p, " ")
  for (i = 1; i <= n; i++) {
    lic_gb = (96*p[i] - 9600) * anni / gb
    printf "  tiering VMware a %d $/core: licenza %.2f + NVMe %.2f = %.2f $/GB -> %.0f $\n", p[i], lic_gb, nvme_gb, lic_gb+nvme_gb, (lic_gb+nvme_gb)*gb
  }
  noi_gb = nvme_gb + 0.25*(ram - nvme_gb)
  printf "  noi: NVMe %.2f + 25%% di (%.2f-%.2f) = %.2f $/GB -> %.0f $\n", nvme_gb, ram, nvme_gb, noi_gb, noi_gb*gb
  printf "\nB) Nutanix ARR per cliente: %.0f $\n", 2630000000/32770
  printf "\nC) per core: OVE %.2f $/core/anno (nodo da 128 core) contro VVF 135-190 e VCF 350\n", 4702.99/128
  printf "  OVE in GB di DRAM: %.1f GB\n", 4702.99/ram
}
