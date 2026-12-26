module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [31:0] q; always_comb case(i) 0:q=a+b; 1:q=a-b; 2:q=$signed(a)<$signed(b); 3:q=a<b; 4:q=$signed({{24{a[7]}},a})>>>b[4:0]; 5:q=w<<b[4:0]; 6:q=sa*sb; default:q=~(a|b); endcase assign y=q; logic signed [31:0] A; assign A=sa; assign r=i==0?32'(a+b):i==1?32'(a-b):i==2?32'(sa<0&&b[7]==0||(a[7]==b[7]&&a[6:0]<b[6:0])||0)*0+32'($signed(a)<$signed(b)):i==3?32'(a<b):i==4?32'({{56{a[7]}},a}>>b[4:0]):i==5?32'(w<<b[4:0]):i==6?32'(sa*sb):{24'hffffff,~(a|b)};

endmodule
