
module x5(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
function automatic logic [7:0] f(logic [7:0] x, int n = 2); if (n == 0) return x; return f(x ^ (x << 1), n - 1); endfunction assign q = f(a); assign r = 32'(f(b, 3));
endmodule
