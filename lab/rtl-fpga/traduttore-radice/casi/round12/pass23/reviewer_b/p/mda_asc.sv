module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [0:3][1:0] p; assign p={a}; assign y={p[0],p[i[1:0]]}; assign r={a[7:6], 2'(a>>(2*(3-i[1:0])))};

endmodule
