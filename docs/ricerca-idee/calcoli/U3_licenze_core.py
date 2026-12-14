#!/usr/bin/env python3
"""U3 - Idee D/E: pedaggi legati ai core (SQL Server, VMware).
Cosa si conta:
 1) SQL Server (prezzi di listino letti in U3030, fonte secondaria Airbyte, ago 2026):
    costo licenza di un server da 16 e 32 core, Enterprise vs Standard vs PostgreSQL (licenza 0),
    e verifica della cifra "circa 175.000 $" per 32 core Enterprise->Standard scritta in U3030.
 2) VMware (U3023): quanti core si pagano con il minimo di 72 su un server da 8 core.
Non si contano: hardware, persone, migrazione, supporto PostgreSQL (non letti).
"""
ENT_2C, STD_2C = 15123, 3945          # perpetua, per pacchetto da 2 core
ENT_SUB, STD_SUB = 5434, 1418         # abbonamento annuo per pacchetto da 2 core
for core in (16, 32):
    pk = core // 2
    print(f"\n{core} core: Enterprise perpetua={pk*ENT_2C:,} $  Standard perpetua={pk*STD_2C:,} $")
    print(f"   differenza Ent->Std perpetua={pk*(ENT_2C-STD_2C):,} $")
    print(f"   abbonamento/anno Ent={pk*ENT_SUB:,} $ Std={pk*STD_SUB:,} $ ; verso PostgreSQL si toglie tutto")
core_server, minimo = 8, 72
print(f"\nVMware: server {core_server} core, minimo {minimo}: si pagano {minimo} core, "
      f"{minimo-core_server} inutili, moltiplicatore {minimo/core_server:.1f}x; da minimo 16: {minimo/16:.1f}x")
