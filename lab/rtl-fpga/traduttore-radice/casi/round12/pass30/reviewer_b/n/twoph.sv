// t - clk=2
module t(input clk,rst_n,input [7:0] d,output [7:0] q,output reg [7:0] a); reg p1,p2; reg [7:0] l1,l2; reg [1:0] c; always @(posedge clk or negedge rst_n) if(!rst_n) begin c<=0; p1<=0; p2<=0; end else begin c<=c+1; p1<=c==0; p2<=c==2; end always @(p1 or d) if(p1) l1=d+l2; always @(p2 or l1) if(p2) l2=l1; assign q=l2; always @(posedge clk) a<=l1^l2; endmodule
