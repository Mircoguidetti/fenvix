module x_rr #(parameter W=2)(input clk, input [W-1:0] a, b, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (a + b) y++; end endmodule
module x_s32(input [31:0] a, output [31:0] y); assign y = a; endmodule
module t_r5(input clk, input [1:0] a, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (a ^~ 2'd1) begin y++; if (y == 9) break; end end endmodule
