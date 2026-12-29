module d10(input clk, input signed [7:0] a, input [7:0] b, input signed [15:0] c, input [3:0] s, output logic signed [23:0] o0,o1,o2,o3,o4,o5,o6,o7, output logic [9:0] cmp);
 always_ff @(posedge clk) begin o0<=a*b+c; o1<=a*$signed({1'b0,b})+c; o2<=a>>>s; o3<=(s[0]?a:b)>>>2; o4<=$signed(a[7:4])*$signed(b[3:0]); o5<=-a; o6<={a,b}+c; o7<=(a+c)>>>1; end
 assign cmp={a<b,a<$signed(b),a>c,a>=0,b>=0,c< -16'sd5,a==b,$signed(a[3:0])<s,(a-b)>0,$signed(a-b)>0};
endmodule
