// Stand-in for fnxs_crc.svh in the copies: same four functions, same way of using them, few gates. It is linear like the real one (that is all
// fnxs_send relies on). It does not see every error: the proofs that use it say nothing about how strong the CRC is.
function automatic logic [255:0] crc_pieces(input logic [511:0] d); crc_pieces = {224'd0, d[31:0] ^ d[95:64] ^ d[191:160] ^ d[287:256]}; endfunction
function automatic logic [31:0] crc_join(input logic [255:0] p); crc_join = p[31:0]; endfunction
function automatic logic [31:0] crc_advance(input logic [31:0] s); crc_advance = {s[30:0], s[31]}; endfunction
function automatic logic [31:0] crc_field(input logic [31:0] c); crc_field = c; endfunction
