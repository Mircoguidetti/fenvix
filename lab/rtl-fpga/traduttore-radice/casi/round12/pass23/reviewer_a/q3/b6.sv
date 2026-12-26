//# b6
module t(input clk, input [7:0] a, output logic [31:0] o); function automatic logic [31:0] f(input [7:0] a, input [31:0] c); byte b; logic [31:0] r; b = a; r = c; r ^= 32'(b >>> 1); return r; endfunction assign o = f(a, {a,a,8'h0,a}); endmodule
