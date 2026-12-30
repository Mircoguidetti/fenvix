// cyclic shift register file read through itself: wide register, blocking, table of masks
module k5 (input logic clk, rst, input logic [127:0] d, input logic [2:0] s, output logic [127:0] q);
  logic [127:0] t [8]; 
  always_ff @(posedge clk) if (rst) q <= d; else begin q <= t[q[2:0]] ^ t[s]; end
  always_comb for (int i = 0; i < 8; i++) t[i] = {d[63:0], d[127:64]} >> (i * 7);
endmodule
