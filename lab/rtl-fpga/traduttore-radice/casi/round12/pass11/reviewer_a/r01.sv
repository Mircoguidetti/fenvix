module r01(input clk, input en, input [7:0] a, output [7:0] y, z, w);
 logic [7:0] r, s = 8'd5, t; initial t = 8'd9;
 always_ff @(posedge clk) r <= a;
 always_ff @(posedge clk) s <= a;
 always_ff @(posedge clk) t <= a;
 assign y = r ^ s; assign z = r - t; assign w = t / s;
endmodule
