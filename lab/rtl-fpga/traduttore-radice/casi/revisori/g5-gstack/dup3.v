module t(input clk, input rst, input [7:0] x, output [7:0] y, output [7:0] z);
reg [7:0] a, b;
always @(posedge clk) if (rst) a <= 0; else a <= x;
always @(posedge clk) if (rst) b <= 0; else b <= x;
assign y = a; assign z = ~b;
endmodule
