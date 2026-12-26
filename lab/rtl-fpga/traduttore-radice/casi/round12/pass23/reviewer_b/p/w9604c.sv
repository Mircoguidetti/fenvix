module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin casez({a,b}) {8'h3?,8'b1???_????}: y=1; {8'h?5,8'h0?}: y=2; default: y=3; endcase end assign r=a[7:4]==3&&b[7]?1:a[3:0]==5&&b[7:4]==0?2:3;

endmodule
