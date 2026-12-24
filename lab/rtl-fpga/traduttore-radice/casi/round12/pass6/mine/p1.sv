module p1(input clk, input rst_n, input [32:0] a, input [1:0] i, j, input [2:0] k, output [131:0] o1, o2, o3);
  typedef logic [32:0] e_t; typedef e_t [-2:-1] p6_t; typedef p6_t [0:1] p7_t;
  p7_t v2 [1:3];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v2 <= '{default: '0}; else v2[2][2'(k)][int'(j)+(-2)] <= a;
  assign o1 = v2[1]; assign o2 = v2[2]; assign o3 = v2[3];
endmodule
