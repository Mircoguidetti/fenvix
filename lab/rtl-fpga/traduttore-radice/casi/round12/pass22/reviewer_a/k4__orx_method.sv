// orx method
module t(input [7:0] a, output [31:0] g, h); localparam logic [3:0] SIZE [2] = '{4'd12, 4'd8}; localparam int T = SIZE.xor(); assign g = T; assign h = 4; endmodule
