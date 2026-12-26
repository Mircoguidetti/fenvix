interface ii #(parameter int N = 4)(); function automatic logic [7:0] f(input int m); logic [3:0] v; v = 0; for (int i = 0; i < m; i++) v[i] = i[0] ^ 1; f = v; endfunction
localparam logic [7:0] K = f(N); endinterface
module r6(input clk, output [7:0] o, output e1); ii #(6) x(); assign o = x.K; assign e1 = o != 5; endmodule
