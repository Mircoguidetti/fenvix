module t(input clk, input [3:0] d, output logic [3:0] q, output [3:0] y); always_ff @(posedge clk) q <= #1 d; assign #2 y = q; endmodule
