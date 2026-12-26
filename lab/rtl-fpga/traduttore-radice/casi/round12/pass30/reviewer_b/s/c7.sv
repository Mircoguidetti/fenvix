// t - clk=2
module t(input clk, input [1:0] s, input [7:0] d, output reg [7:0] o); reg [7:0] v[0:3]; integer i; always @* begin for(i=0;i<4;i=i+1) v[i]=d+i; v[s]=8'h0; o=v[0]^v[1]^v[2]^v[3]; end endmodule
