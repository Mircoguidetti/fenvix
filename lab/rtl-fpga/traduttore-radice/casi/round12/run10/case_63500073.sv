//C clk=2
module case_63500073_n(input [1:0] i, output o); assign o = ^i; endmodule
module case_63500073(input clk, input [3:0] a, input [3:0] b, output [11:0] z);
  function automatic logic f(input logic p, input logic q); if (p) return q; return ~q & p | q; endfunction
  logic [1:0] v0 [0:1];
  logic [3:0] v1;
  logic [1:0] v2 [0:1];
  assign v2[0][1] = ((~b[2]) ^ (b[1] ^ a[1]));
  assign v0[1][1] = (v0[0][1] ^ v0[0][1]);
  assign v1[1] = v0[1][0];
  case_63500073_n u1(.i({v1[2], (b[3] & v1[2])}), .o(v2[1][0]));
  always @* begin v1[2] = ((~b[2]) ? b[3] : (b[1] ? a[3] : b[1])); v1[3] = ((v2[0][1] & v2[1][0]) ? v2[1][0] : b[1]); v2[0][0] = ((v1[0] & v2[1][1]) | (v1[2] ? v2[1][1] : b[2])); v0[0][1] = v2[1][1]; if (v2[0][0]) v0[1][0] = 1; else v0[1][0] = 0; end
  always @* begin v1[0] = v2[1][0]; v0[0][0] = (v2[0][0] ? (v2[0][1] ? v1[3] : v2[0][0]) : v2[1][0]); end
  case_63500073_n u2(.i({v1[0], ((v2[1][0] ? v1[0] : v1[0]) ? (b[2] ? v1[0] : v2[1][0]) : (~a[0]))}), .o(v2[1][1]));
  assign z = {v1[2], v2[0][1], v2[1][0], v1[3], v1[0], v2[1][1], v2[0][0], v0[0][0], v0[0][1], v0[1][0], v0[1][1], v1[1]};
endmodule
