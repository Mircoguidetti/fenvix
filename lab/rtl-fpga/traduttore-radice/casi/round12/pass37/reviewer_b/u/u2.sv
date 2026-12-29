module u2(input clk,input we,input [1:0] a,input [15:0] d,x,output reg [15:0] q,output y,output reg [7:0] c);
 reg [15:0] m[4]; initial begin m[0]=1;m[1]=2;m[2]=3;m[3]=4; q=16'h55; end
 always @(posedge clk) begin if(we) m[a]<=d|1; q<=m[a]; c<=c+(q[0]?0:1); end assign y=x==16'h7777 && !q[0];
endmodule
