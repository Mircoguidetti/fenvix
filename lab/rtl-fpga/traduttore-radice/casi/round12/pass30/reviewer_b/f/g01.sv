// t - clk=2
module t(input clk, input [2:0] s, input [7:0] d, output reg [7:0] y, z); reg [7:0] m[7:0]; always @(posedge clk) m[s]<=d; reg [7:0] tmp; integer i; always @* begin y=8'h00; z=8'hff; for(i=7;i>=0;i=i-1) begin tmp=m[i]; if(tmp>y) y=tmp; if(tmp<z) z=tmp; end end endmodule
