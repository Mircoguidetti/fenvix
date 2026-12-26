// gc4 gen if signed compare
module t(input [7:0] a, output [31:0] g, h); localparam signed [7:0] K = -1; if (K < 8'd5) assign g = 1; else assign g = 2; assign h = 2; endmodule
