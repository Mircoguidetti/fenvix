//# b4
module t(input clk, input [7:0] a, output logic [31:0] o); function automatic logic [31:0] f(input [7:0] a); byte b; logic [31:0] r; b = a; r = 0; r ^= 32'(b >>> 1); return r; endfunction assign o = f(a); endmodule
