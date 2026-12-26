// sum_direct
module t(input [7:0] a, output [31:0] g, h); localparam logic [7:0] SIZE [4] = '{8'd100, 8'd80, 8'd60, 8'd40}; localparam int TOTAL = SIZE.sum(); assign g = TOTAL; assign h = 24; endmodule
