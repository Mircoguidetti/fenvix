// sc6 unit
localparam X = 3; 
module t(input [7:0] a, output [7:0] g, h); wire [7:0] y = a + X; localparam X = 4; assign g = y + X; assign h = a + 7; endmodule
