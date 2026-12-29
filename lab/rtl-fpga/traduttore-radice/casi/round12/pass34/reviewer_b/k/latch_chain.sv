module t(input clk, input [3:0] d, output [3:0] q, output reg [3:0] f); reg [3:0] m, s; always @* if (!clk) m = d; always @* if (clk) s = m; assign q = s; always @(posedge clk) f <= m ^ s; endmodule
