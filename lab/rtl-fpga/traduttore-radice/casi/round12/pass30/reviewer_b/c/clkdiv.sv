// t - clk=2
module t(input clk, rst_n, input [3:0] d, output reg [3:0] a, b, output ck2o); reg ck2; reg [1:0] c; always @(posedge clk or negedge rst_n) if(!rst_n) begin ck2<=0; c<=0; end else begin c<=c+1; if(c==2) begin ck2<=~ck2; c<=0; end end always @(posedge ck2 or negedge rst_n) if(!rst_n) a<=0; else a<=a+d; always @(posedge clk) b<=a; assign ck2o=ck2; endmodule
