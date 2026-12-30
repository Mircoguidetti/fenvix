package gf; function automatic logic [7:0] x2(input logic [7:0] a); return {a[6:0], 1'b0} ^ (a[7] ? 8'h1b : 8'h0); endfunction
 function automatic logic [7:0] mul(input logic [7:0] a, b); logic [7:0] p, t; p = '0; t = a; for (int i = 0; i < 8; i++) begin if (b[i]) p ^= t; t = x2(t); end return p; endfunction
 function automatic logic [7:0] inv(input logic [7:0] a); logic [7:0] r, t; r = 8'd1; t = a; for (int i = 0; i < 7; i++) begin t = mul(t, t); r = mul(r, t); end return r; endfunction
 function automatic logic [7:0] sb(input logic [7:0] a); logic [7:0] i; i = inv(a); return i ^ {i[6:0], i[7]} ^ {i[5:0], i[7:6]} ^ {i[4:0], i[7:5]} ^ {i[3:0], i[7:4]} ^ 8'h63; endfunction endpackage
module t04 import gf::*; (input logic clk, input logic st, input logic [15:0][7:0] p, k, output logic [15:0][7:0] c, output logic [3:0] r); logic [15:0][7:0] s, kk, sr, mc, nk; logic [7:0] rc;
  localparam logic [255:0][7:0] SB = mk(); function automatic logic [255:0][7:0] mk(); for (int i = 0; i < 256; i++) mk[i] = sb(8'(i)); endfunction
  always_comb begin for (int i = 0; i < 16; i++) sr[i] = SB[s[(i + 4 * (i % 4)) % 16]]; for (int j = 0; j < 4; j++) for (int i = 0; i < 4; i++) mc[4*j+i] = x2(sr[4*j+i]) ^ x2(sr[4*j+(i+1)%4]) ^ sr[4*j+(i+1)%4] ^ sr[4*j+(i+2)%4] ^ sr[4*j+(i+3)%4];
    for (int i = 0; i < 4; i++) nk[i] = kk[i] ^ SB[kk[12 + (i+1)%4]] ^ (i == 0 ? rc : 8'h0); for (int i = 4; i < 16; i++) nk[i] = kk[i] ^ nk[i-4]; end
  always_ff @(posedge clk) if (st) begin s <= p ^ k; kk <= k; r <= 1; rc <= 1; end else if (r != 0) begin s <= (r == 10 ? sr : mc) ^ nk; kk <= nk; rc <= x2(rc); r <= r == 10 ? 0 : r + 1; if (r == 10) c <= sr ^ nk; end
endmodule
