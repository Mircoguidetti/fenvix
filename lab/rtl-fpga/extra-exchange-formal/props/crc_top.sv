// The functions of fnxs_crc.svh as a circuit, for crc_table.py: one step of the CRC over a line, and the part of the field `crc` of a header.
module crc_top (input logic [31:0] s, c, input logic [511:0] d, output logic [31:0] next, field);
  `include "fnxs_crc.svh"
  assign next = crc_advance(s) ^ crc_join(crc_pieces(d));
  assign field = crc_field(c);
endmodule
