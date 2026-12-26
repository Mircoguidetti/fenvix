module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [-2:1][3:0] m; assign m={a,b}; assign y={m[-2],m[-1],m[1]}; assign r={a[7:4],a[3:0],b[3:0]};

endmodule
