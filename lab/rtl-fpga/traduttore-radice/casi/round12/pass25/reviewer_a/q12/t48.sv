
module t48(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; logic en; always_latch if (!clk) en = c; wire g = clk & en; always_ff @(posedge g) q <= a; always_ff @(posedge clk) if (c) w <= a; assign y = q; assign e = w;
endmodule
