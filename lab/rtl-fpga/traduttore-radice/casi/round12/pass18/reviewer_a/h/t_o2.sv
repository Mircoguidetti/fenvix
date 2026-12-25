module x_rr #(parameter W=2)(input clk, input [W-1:0] a, b, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (a + b) y++; end endmodule
module x_s32(input [31:0] a, output [31:0] y); assign y = a; endmodule
module t_o2(input clk, input signed [3:0] a, output logic [7:0] y); task k(input signed [3:0] x, output signed [3:0] o); o = x; endtask logic [7:0] m [2]; always_ff @(posedge clk) begin k(a, m[a[0]]); y <= m[0]; end endmodule
