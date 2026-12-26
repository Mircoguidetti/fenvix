//# b3
module t(input clk, input [7:0] a, output logic [31:0] o, p); function automatic logic [31:0] f(input [7:0] a); byte b; shortint s; longint l; logic [31:0] r; b = a; s = b * 300; l = longint'(s) * 1000000007; r = 32'(l >>> 9); return r; endfunction localparam [31:0] P = f(8'hb5); assign o = f(a); assign p = P; endmodule
