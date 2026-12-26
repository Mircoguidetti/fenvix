module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={^a & |b, ~&a | ~^b, !a, &{a[3:0],b[7:4]}}; assign r={(($countones(a)&1)!=0)&&b!=0, a!=255||($countones(b)&1)==0,a==0,a[3:0]==15&&b[7:4]==15};

endmodule
