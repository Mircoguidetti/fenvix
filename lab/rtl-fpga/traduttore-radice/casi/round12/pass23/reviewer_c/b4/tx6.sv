
module tx6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); let mx(p,q)=(p>q)?p:q; assign y=mx(a[7:0],b[7:0]); assign e=a[7:0]>b[7:0]?a[7:0]:b[7:0]; endmodule 
