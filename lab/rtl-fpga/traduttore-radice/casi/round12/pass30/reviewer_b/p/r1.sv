// t - clk=2
module t(input clk, input [2:0] i, j, input [7:0] d, input w, output reg [7:0] y, output [7:0] z); reg [7:0] m[0:7]; reg [2:0] p=3'd5; reg v=1'b1; integer st=2; always @(posedge clk) begin if(w) m[i]=d; y=m[j]; if(j==p) m[p]=y+1; p<=p+m[i][2:0]; {v,m[6]}<={m[6][0],v,m[6][7:1]}; st<=st==9?0:st+1; end assign z=m[st[2:0]]^{8{v}}; endmodule
