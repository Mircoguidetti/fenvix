module r3(input clk, output [7:0] o, output e1); sub #(.M(3)) b(o, e1); endmodule
module sub #(parameter int M = 1, localparam int N = 2 * M)(output [7:0] o, output e);
function automatic logic [7:0] f(input int m); logic [3:0] v; v = 0; for (int i = 0; i < m; i++) v[i] = i[0] ^ 1; f = v; endfunction
localparam logic [7:0] K = f(N); assign o = K; assign e = K != 5;
endmodule
