module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={(a+1'b1)==0,(a+1'b1)==8'd0,!(a+1'b1),~a==0,(a-b)<0,a==-1,sa<4'd8,(a<<1)==0,a=='1,(a+b)>8'hff,(a+b)>255}; assign r={1'b0,a==255,a==255,1'b0,1'b0,1'b0,a<8,a==0,a==255,1'b0,9'(a+b)>255};

endmodule
