#!/usr/bin/env python3
"""Writes fnxs_crc.svh: the CRC-32C of a 64-byte line as 32 XORs over 512 bits.

M[j] says which bits of the line change bit j of the register, starting from a register at 0. The CRC is linear and the register
enters as an XOR into the first 4 bytes, so a whole step is  s' = M·(line XOR {0, s}) = M·line XOR M·{0, s}.
The start at all ones and the final inversion (SCAMBIO.md §2) are up to whoever uses it.
Usage: make_crc.py > fnxs_crc.svh"""


def byte_step(s):
    for _ in range(8):
        s = (s >> 1) ^ (0x82F63B78 if s & 1 else 0)
    return s


def crc_line(line, s=0):
    for i in range(64):
        s = (s >> 8) ^ byte_step((s ^ (line >> (8 * i))) & 0xFF)
    return s


def crc32c(data):
    s = 0xFFFFFFFF
    for b in data:
        s = (s >> 8) ^ byte_step((s ^ b) & 0xFF)
    return s ^ 0xFFFFFFFF


if __name__ == "__main__":
    assert crc32c(b"123456789") == 0xE3069283
    col = [crc_line(1 << k) for k in range(512)]
    print("// Written by make_crc.py: not to be changed by hand. CRC-32C of a 512-bit line, bit j = ^(M[j] & line), M[j] = CRC_M[512*j +: 512].")
    print("localparam logic [16383:0] CRC_M = {        // M[31] at the top")
    for j in reversed(range(32)):
        m = sum(((col[k] >> j) & 1) << k for k in range(512))
        print(f"  512'h{m:0128x}" + ("," if j else ""))
    print("};")
    print("""// 8 pieces of 64 bits: the first stage. The second one is the XOR of the pieces (crc_join).
function automatic logic [255:0] crc_pieces(input logic [511:0] d);
  for (int j = 0; j < 32; j++)
    for (int g = 0; g < 8; g++) crc_pieces[j*8 + g] = ^(CRC_M[j*512 + g*64 +: 64] & d[g*64 +: 64]);
endfunction
function automatic logic [31:0] crc_join(input logic [255:0] p);
  for (int j = 0; j < 32; j++) crc_join[j] = ^p[j*8 +: 8];
endfunction
// the register moved by one line: M·{0, s}
function automatic logic [31:0] crc_advance(input logic [31:0] s);
  for (int j = 0; j < 32; j++) crc_advance[j] = ^(CRC_M[j*512 +: 32] & s);
endfunction
// the contribution of bytes 20-23 of a line: it serves to take its crc field out of the header that was read
function automatic logic [31:0] crc_field(input logic [31:0] c);
  for (int j = 0; j < 32; j++) crc_field[j] = ^(CRC_M[j*512 + 160 +: 32] & c);
endfunction""")
