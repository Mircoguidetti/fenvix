module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [1:0][3:0][7:0] m; assign m={w,a,b,w[15:0]}; assign y={m[1][2:1],m[0][3][7:4],m[i[0]][1:0][1]}; assign r={w[23:8],a[7:4],i[0]?w[15:8]:w[15:8]};

endmodule
