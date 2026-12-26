module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0] t[3]; assign t='{a[3:0],b[3:0],a[7:4]}; assign y=t.sum()==0; wire [3:0] s=a[3:0]+b[3:0]+a[7:4]; assign r=s==0;

endmodule
