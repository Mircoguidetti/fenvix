module x_rr #(parameter W=2)(input clk, input [W-1:0] a, b, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (a + b) y++; end endmodule
module x_s32(input [31:0] a, output [31:0] y); assign y = a; endmodule
module t_sg(input clk, input [15:0] a, output logic [31:0] y); always_comb begin logic [31:0] t = 16'({<<{a}}); y = t; end endmodule
