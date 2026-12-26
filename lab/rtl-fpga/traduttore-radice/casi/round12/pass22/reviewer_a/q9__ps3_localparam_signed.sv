// ps3 localparam signed
module t(input [7:0] a, output [15:0] g, h); localparam signed P = 4'd9; assign g = P; assign h = 16'hfff9; endmodule
