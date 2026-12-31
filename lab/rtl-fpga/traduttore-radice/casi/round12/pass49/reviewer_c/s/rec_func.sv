//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
function automatic [7:0] g(input [7:0] x, input int n); return n == 0 ? x : g(x >> 1, n - 1) ^ x; endfunction assign y = g(a, 4); assign z = '0;
endmodule
