//C clk=2
module case_63501374_n(input [1:0] i, output o); assign o = ^i; endmodule
module case_63501374(input clk, input [3:0] a, input [3:0] b, output [16:0] z);
  function automatic logic f(input logic p, input logic q); if (p) return q; return ~q & p | q; endfunction
  logic [3:0] v0 [0:1];
  logic [3:0] v1 [0:1];
  logic [7:0] v2;
  assign v0[1][2] = ((v1[1][3] & v2[1]) ? (v2[4] ^ b[2]) : b[3]);
  case_63501374_n u9(.i({f(v0[0][3], v2[7]), f((v2[4] | v1[0][1]), f(v2[7], v0[0][3]))}), .o(v1[0][3]));
  assign v2[6] = (b[2] ^ v1[0][2]);
  always @* begin v2[2] = 0; if (((v2[4] | a[2]) & (v1[0][2] ? v1[0][2] : v1[1][3]))) v2[2] = 1; v2[7] = (v2[6] ? v1[0][2] : (v0[1][3] | v2[2])); v0[0][3] = a[2]; v1[1][2] = 0; if ((f(v1[0][3], v0[0][2]) ^ (v1[0][3] | b[0]))) v1[1][2] = 1; if ((v1[1][2] ^ (v2[5] ? v2[5] : v1[1][2]))) v0[0][1] = 1; else v0[0][1] = 0; end
  assign v1[0][1] = v2[2];
  assign v0[0][2] = v1[0][3];
  case_63501374_n u11(.i({(v2[7] ^ (v0[0][3] & v2[1])), (~(v0[0][2] ? v0[0][3] : v0[0][3]))}), .o(v2[5]));
  assign v2[1] = ((a[3] ? b[1] : b[2]) ? (b[2] ? b[0] : a[3]) : (a[1] ^ b[3]));
  assign v1[0][2] = (f(v1[0][0], b[3]) ^ v1[0][0]);
  assign v1[1][3] = ((v1[0][0] ^ v2[1]) ? b[1] : (~v1[0][0]));
  case_63501374_n u0(.i({a[2], a[3]}), .o(v1[0][0]));
  case_63501374_n u8(.i({((v2[2] ? v2[4] : v1[0][1]) ? v1[0][1] : (v2[4] | v2[2])), (~(v2[6] & v1[0][2]))}), .o(v0[1][3]));
  assign v2[4] = b[2];
  assign v2[3] = 0;
  assign v2[0] = a[0];
  assign v0[1][1] = 1;
  assign v1[1][0] = 1;
  assign v1[1][1] = 0;
  assign v0[1][0] = a[0];
  assign v0[0][0] = 0;
  assign z = {v1[0][0], v2[1], v1[1][3], v2[4], v0[1][2], v1[0][2], v2[2], v2[6], v1[0][1], v0[1][3], v2[7], v0[0][3], v1[0][3], v0[0][2], v2[5], v1[1][2], v0[0][1]};
endmodule
