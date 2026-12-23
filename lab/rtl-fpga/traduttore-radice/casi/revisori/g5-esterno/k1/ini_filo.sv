module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r;
 wire [3:0] w; assign w = 4'd6; initial r = w; always @(posedge clk) if (en) r <= d;
 assign y = r;
endmodule
