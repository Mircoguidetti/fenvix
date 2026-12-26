module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0] m[2][4]; always_ff @(posedge clk) m[i[0]]<='{a[3:0],b[3:0],a[7:4],b[7:4]}; assign y={m[0][0],m[1][3]}; logic [3:0] p,q; always_ff @(posedge clk) if(i[0]) q<=b[7:4]; else p<=a[3:0]; assign r={p,q};

endmodule
