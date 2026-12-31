// growing but with a subtraction in one branch
module n03(input logic clk, input logic [3:0] m, input logic [3:0][7:0] s, output logic [31:0] q);
  int p; logic [31:0] b;
  always_comb begin b = '0; p = 0; for (int i = 0; i < 4; i++) begin b[p +: 8] = s[i]; if (m[i]) p = p - 4; else p = p + 8; end end
  always_ff @(posedge clk) q <= b;
endmodule
