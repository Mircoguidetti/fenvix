//# b2
module t(input clk, input [7:0] a, output logic [31:0] o, p); function automatic logic [31:0] f(input [7:0] a); byte b; logic [31:0] r; b = a; r = 0; r ^= 32'(b >>> 1); return r; endfunction localparam [31:0] P = f(8'hb5); assign o = f(a); assign p = P; endmodule
