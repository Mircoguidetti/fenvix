module neg(input clk, input [3:0] d, output logic [3:0] q, output [3:0] y); logic [3:0] p; always_ff @(negedge clk) p <= d; always_ff @(posedge clk) q <= p; assign y = clk ? q : p; endmodule
