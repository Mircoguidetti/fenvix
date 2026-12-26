//# b5
module t(input clk, input [7:0] a, output logic [31:0] o);  function automatic logic [31:0] f(input logic [7:0] a); logic [31:0] r = 0; byte b; shortint s; longint l; b = a; s = b * 300; l = longint'(s) * 1000000007; r = 32'(l >>> 9); r ^= 32'(b >>> 1); return r; endfunction assign o = f(a); endmodule
