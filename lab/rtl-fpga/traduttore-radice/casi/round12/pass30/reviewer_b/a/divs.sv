// t - clk=2
module t(input clk, rst_n, input st, input [15:0] a, input [7:0] b, output reg [15:0] q, output reg [7:0] r, output reg dn);
 reg [23:0] w; reg [4:0] c; reg [7:0] dv; wire [24:0] sh={w,1'b0}; wire [8:0] df=sh[24:16]-{1'b0,dv};
 always @(posedge clk or negedge rst_n) if(~rst_n) begin c<=0; dn<=0; w<=0; dv<=0; q<=0; r<=0; end else begin dn<=1'b0; if(c==0) begin if(st) begin w<={8'd0,a}; dv<=b; c<=16; end end else begin c<=c-5'd1; w <= df[8] ? sh[23:0] : {df[7:0],sh[15:1],1'b1}; if(c==1) begin dn<=1; {r,q} <= df[8]? sh[23:0] : {df[7:0],sh[15:1],1'b1}; end end end
endmodule
