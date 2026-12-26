module r2(input clk, output [7:0] o, p, output e1, e2); sub #(4) a(o, e1); sub #(6) b(p, e2); endmodule
module sub #(parameter int N = 4)(output [7:0] o, output e);
function automatic logic [7:0] g(input int m); logic [3:0] v; v = 4'b1001; g = 0; for (int i = 0; i < m; i++) g = g + v[i]; endfunction
localparam logic [7:0] K = g(N); assign o = K; assign e = K != 2;
endmodule
