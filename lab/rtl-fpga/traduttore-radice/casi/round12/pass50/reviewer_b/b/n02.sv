// growing: 32 bit signed, starts at 0, additions; can go past the end
module n02(input logic clk, input logic [3:0][3:0] len, input logic [3:0][7:0] s, output logic [31:0] q, output logic [5:0] e);
  int p; logic [31:0] b;
  always_comb begin b = '0; p = 0; for (int i = 0; i < 4; i++) begin b[p +: 8] = s[i]; p = p + len[i]; end end
  always_ff @(posedge clk) begin q <= b; e <= p[5:0]; end
endmodule
