// filo a tre stati interno
module t(input clk, input [3:0] d, input en, output reg [3:0] q); wire [3:0] w; assign w = en ? d : 4'bz; always @(posedge clk) q <= w; endmodule
