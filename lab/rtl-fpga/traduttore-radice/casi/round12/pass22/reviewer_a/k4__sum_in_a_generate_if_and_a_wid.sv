// sum in a generate if and a width
module t(input [7:0] a, output [31:0] g, h); localparam logic [3:0] SIZE [2] = '{4'd12, 4'd8}; logic [int'(SIZE.sum())-1:0] w; assign w = '1; assign g = w; assign h = 4'hf; endmodule
