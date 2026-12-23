module t(input clk, input rst, input [3:0] x, output reg [3:0] z = 4'd3); always @(posedge clk) begin z <= x; end  endmodule
