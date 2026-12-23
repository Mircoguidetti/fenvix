module z_on_wire(input clk, input a, input [3:0] x, output reg [3:0] q); wire [3:0] w; assign w = a ? 4'bzz11 : x; always @(posedge clk) q <= w; endmodule
