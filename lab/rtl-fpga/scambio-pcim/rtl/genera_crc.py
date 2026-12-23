#!/usr/bin/env python3
"""Scrive fnxs_crc.svh: il CRC-32C di una riga da 64 byte come 32 XOR su 512 bit.

M[j] dice quali bit della riga cambiano il bit j del registro, partendo da un registro a 0. Il CRC è lineare e il registro
entra in XOR nei primi 4 byte, quindi un passo intero è  s' = M·(riga XOR {0, s}) = M·riga XOR M·{0, s}.
Partenza a tutti 1 e inversione finale (SCAMBIO.md §2) li mette chi lo usa.
Uso: genera_crc.py > fnxs_crc.svh"""


def passo_byte(s):
    for _ in range(8):
        s = (s >> 1) ^ (0x82F63B78 if s & 1 else 0)
    return s


def crc_riga(riga, s=0):
    for i in range(64):
        s = (s >> 8) ^ passo_byte((s ^ (riga >> (8 * i))) & 0xFF)
    return s


def crc32c(dati):
    s = 0xFFFFFFFF
    for b in dati:
        s = (s >> 8) ^ passo_byte((s ^ b) & 0xFF)
    return s ^ 0xFFFFFFFF


if __name__ == "__main__":
    assert crc32c(b"123456789") == 0xE3069283
    col = [crc_riga(1 << k) for k in range(512)]
    print("// Scritto da genera_crc.py: non si cambia a mano. CRC-32C di una riga da 512 bit, bit j = ^(M[j] & riga), M[j] = CRC_M[512*j +: 512].")
    print("localparam logic [16383:0] CRC_M = {        // M[31] in alto")
    for j in reversed(range(32)):
        m = sum(((col[k] >> j) & 1) << k for k in range(512))
        print(f"  512'h{m:0128x}" + ("," if j else ""))
    print("};")
    print("""// 8 pezzi da 64 bit: il primo stadio. Il secondo è lo XOR dei pezzi (crc_unisci).
function automatic logic [255:0] crc_pezzi(input logic [511:0] d);
  for (int j = 0; j < 32; j++)
    for (int g = 0; g < 8; g++) crc_pezzi[j*8 + g] = ^(CRC_M[j*512 + g*64 +: 64] & d[g*64 +: 64]);
endfunction
function automatic logic [31:0] crc_unisci(input logic [255:0] p);
  for (int j = 0; j < 32; j++) crc_unisci[j] = ^p[j*8 +: 8];
endfunction
// il registro spostato di una riga: M·{0, s}
function automatic logic [31:0] crc_avanti(input logic [31:0] s);
  for (int j = 0; j < 32; j++) crc_avanti[j] = ^(CRC_M[j*512 +: 32] & s);
endfunction
// il contributo dei byte 20-23 di una riga: serve a togliere dalla testata letta il suo campo crc
function automatic logic [31:0] crc_campo(input logic [31:0] c);
  for (int j = 0; j < 32; j++) crc_campo[j] = ^(CRC_M[j*512 + 160 +: 32] & c);
endfunction""")
