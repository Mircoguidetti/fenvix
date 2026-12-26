// t - clk=2
module t(input clk, rst_n, input [7:0] i, output [7:0] o, output reg [15:0] c); reg [7:0] sr[0:3]; `define TAP(n) sr[n][7:4]^sr[n][3:0] 
 wire [3:0] x=`TAP(0), y=`TAP(3); assign o={x,y}; always @(posedge clk, negedge rst_n) begin:blk integer j; if(~rst_n) begin for(j=0;j<4;j=j+1) sr[j]<=j; c<=16'd0; end else begin sr[0]<=i; for(j=1;j<4;j=j+1) sr[j]<=sr[j-1]; c<=c+{12'b0,x}-{{12{y[3]}},y}; end end endmodule
