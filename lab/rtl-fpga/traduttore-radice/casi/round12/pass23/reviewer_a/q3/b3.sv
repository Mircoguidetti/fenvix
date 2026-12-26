//# b3
module t(input clk, input [7:0] a, output logic [31:0] o); function automatic logic [31:0] f(input [7:0] a); shortint s; longint l; logic [31:0] r; s = a * 300; l = longint'(s) * 1000000007; r = 32'(l >>> 9); return r; endfunction assign o = f(a); endmodule
