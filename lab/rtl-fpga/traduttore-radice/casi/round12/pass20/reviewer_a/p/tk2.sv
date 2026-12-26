
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task automatic two(output [7:0] x, y); x = a; y = b; endtask always_comb begin logic [7:0] m; two(m, m); o = m; end assign e = b;
endmodule
