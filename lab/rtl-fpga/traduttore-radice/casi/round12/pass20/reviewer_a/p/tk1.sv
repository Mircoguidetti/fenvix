
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task automatic sw(inout [7:0] x, y); logic [7:0] t; t = x; x = y; y = t; endtask always_comb begin logic [7:0] m, n; m = a; n = b; sw(m, n); o = {m, n}; end assign e = {b, a};
endmodule
