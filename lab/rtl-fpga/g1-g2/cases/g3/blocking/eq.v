module sub(input clk, input [7:0] d, output reg [7:0] q); initial q = 0; always @(posedge clk) q = q + d; endmodule
module eq(input clk, input [7:0] in, output [7:0] y, output [7:0] z);
  wire [7:0] t; sub s(.clk(clk), .d(in), .q(t)); assign y = t ^ in; reg [7:0] r = 0; always @(posedge clk) r <= r + t; assign z = r;
endmodule
