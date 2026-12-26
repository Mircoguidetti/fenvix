module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0][7:0] m; assign m=w; assign y={m[1+:2],m[i[0]+:2],m[3-:2]}; assign r={w[23:8],16'(w>>(8*i[0])),w[31:16]};

endmodule
