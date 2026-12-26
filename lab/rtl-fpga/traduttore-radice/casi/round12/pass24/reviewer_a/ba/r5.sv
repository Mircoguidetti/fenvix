module r5(input clk, output [7:0] o, p, output e1, e2); sub a(o, e1); sub b(p, e2); defparam b.N = 6; endmodule
module sub(output [7:0] o, output e); parameter int N = 4;
function automatic logic [7:0] f(input int m); logic [3:0] v; v = 0; for (int i = 0; i < m; i++) v[i] = i[0] ^ 1; f = v; endfunction
localparam logic [7:0] K = f(N); assign o = K; assign e = K != 5;
endmodule
