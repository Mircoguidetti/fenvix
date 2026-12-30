module x03(input clk, input [7:0] d, output reg [7:0] q); always @(posedge clk or negedge clk) q <= d + q; endmodule
