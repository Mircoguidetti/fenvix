//C clk=2
module case_42600145_n(input [1:0] i, output o); assign o = ^i; endmodule
module case_42600145(input clk, input [3:0] a, input [3:0] b, output [22:0] z);
  function automatic logic f(input logic p, input logic q); if (p) return q; return ~q & p | q; endfunction
  logic [7:0] v0;
  logic [7:0] v1;
  logic [7:0] v2;
  assign v1[2] = v0[7];
  assign v1[3] = b[2];
  always @* begin if (v0[1]) v2[5] = 1; else v2[5] = 0; v1[5] = (~f(v0[0], v1[1])); v0[7] = (v1[5] ^ (v0[2] ? a[3] : v0[3])); end
  assign v2[4] = ((v2[0] ^ v1[2]) | (v1[2] ^ v0[4]));
  assign v1[7] = ((a[0] | b[2]) ? (b[1] & b[3]) : f(a[3], a[0]));
  assign v0[2] = v1[5];
  assign v1[1] = b[3];
  assign v2[2] = f((~v1[5]), v2[6]);
  assign v2[7] = f((~v1[3]), (b[2] ? v1[3] : v0[3]));
  assign v2[0] = v1[2];
  assign v0[5] = ((v1[6] ^ v2[4]) ^ v1[2]);
  assign v1[0] = ((~v0[0]) ? (v2[5] ? v1[1] : v2[5]) : (v0[0] ? b[3] : b[2]));
  assign v2[6] = ((v2[5] | v0[1]) | v1[5]);
  assign v0[3] = ((b[0] ? b[1] : a[0]) ? b[0] : (~b[2]));
  assign v0[1] = (a[3] | (v1[1] | v1[3]));
  assign v2[1] = f((v0[0] & v0[1]), (b[0] | v0[3]));
  assign v0[4] = (~(v0[2] ? v2[2] : v2[2]));
  case_42600145_n u10(.i({b[3], ((v2[5] ^ v2[5]) & (v1[5] ? v2[1] : v0[1]))}), .o(v1[4]));
  always_comb begin v1[6] = 0; if (v0[2]) v1[6] = 1; v2[3] = 0; if ((f(v2[4], v1[7]) ^ v2[0])) v2[3] = 1; end
  case_42600145_n u6(.i({(v1[7] | v0[1]), ((v2[7] | v1[1]) | (v0[1] & v1[1]))}), .o(v0[0]));
  assign v0[6] = 1;
  assign z = {v1[7], v0[3], v1[3], v2[7], v1[1], v0[1], v0[0], v2[1], v2[5], v1[0], v1[5], v2[6], v1[4], v0[2], v2[2], v0[7], v0[4], v1[6], v1[2], v2[0], v2[4], v0[5], v2[3]};
endmodule
