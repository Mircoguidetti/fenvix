//# b2
module t(input clk, input [7:0] a, output logic [31:0] o); function automatic [31:0] f(input [7:0] a); byte b; b = a; return 32'(b >>> 1); endfunction assign o = f(a); endmodule
