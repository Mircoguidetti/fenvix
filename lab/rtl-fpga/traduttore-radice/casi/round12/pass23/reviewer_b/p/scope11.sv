module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
genvar g; int k; for(g=0;g<2;g++) begin: L logic [7:0] t; assign t=a+g; if(g==1) assign y=L[0].t+t; end assign r=8'(a)+8'(a+1);

endmodule
