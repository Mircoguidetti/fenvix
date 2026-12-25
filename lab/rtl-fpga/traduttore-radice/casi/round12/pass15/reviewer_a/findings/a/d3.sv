module t(input clk, input [7:0] d, output reg [7:0] q, z); always @(posedge clk) q <= #1 d; always @(negedge clk) z <= #3 q; endmodule
