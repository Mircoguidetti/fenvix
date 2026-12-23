module s(input clk, input [3:0] x, output [3:0] y); reg [3:0] do; always @(posedge clk) do <= x; assign y = do; endmodule
