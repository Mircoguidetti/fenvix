module x1(input clk, input [7:0] d, output [7:0] o, output e1);
function automatic int f(input int m, input int k = 3, input logic [7:0] v = 8'h5a); f = 0; for (int i = 0; i < m; i++) f += v[i] ? k : 1; endfunction
localparam int K = f(8), L = f(.v(8'hff), .m(4)); assign o = K + L + d; assign e1 = K != 16 || L != 12; endmodule
