module cfg(input [1:0] mode, input [3:0] k, output reg [3:0] y); wire on = |mode; always @(on) if (on) y = k; else y = 0; endmodule
module cu3(input clk, input [3:0] a, output [3:0] y, output [3:0] z); wire [3:0] d; wire [1:0] m = 2'd2; cfg u(.mode(m), .k(4'd6), .y(d)); assign y = a ^ d; wire [1:0] m2 = ~m; reg [3:0] t; always @(m2) t = 4'd3; assign z = t + a; endmodule
