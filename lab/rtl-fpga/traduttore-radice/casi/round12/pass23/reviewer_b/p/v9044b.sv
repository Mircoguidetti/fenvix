module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wor [3:0] q; assign q[0]=a[0]; assign q[0]=b[0]; assign q[1]=a[1]; assign q[2]=a[2]; assign q[3]=a[3]; assign y=q; assign r={a[3:1],a[0]|b[0]};

endmodule
