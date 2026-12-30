module m22(input clk, input [3:0] a, output logic [3:0] y); // z in the default, tri-state inside, wire with strength
tri [3:0] t; assign t = a[0] ? a : 4'bz; assign t = !a[0] ? ~a : 4'bz; always_ff @(posedge clk) y <= t; endmodule
