module pb4(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
parameter [3:0] P = -1; parameter signed [3:0] Q = 15; localparam R = 4'shf; assign e1 = P < 0; assign e2 = Q > 0; assign e3 = R > 0; assign e4 = -4'shf != 1; assign e5 = 'h1_0000_0000 != 33'h1_0000_0000; assign o = 0;
endmodule
