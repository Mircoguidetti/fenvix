module stream_assign(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [11:0] w; assign w = {<<2{d}}; always @(posedge clk) q <= w;
endmodule

