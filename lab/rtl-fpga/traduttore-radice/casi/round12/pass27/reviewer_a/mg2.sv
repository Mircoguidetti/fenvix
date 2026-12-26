module cnt #(parameter STEP = 2)(input clk, input [7:0] d, output reg [15:0] q); always @(posedge clk) q <= {d, 1'b1} + STEP; endmodule
module mg2(input clk, input [7:0] d, output [15:0] a, b); cnt #(.STEP(3)) u(clk, d, a); cnt #(.STEP(8'd3)) v(clk, d, b); endmodule
