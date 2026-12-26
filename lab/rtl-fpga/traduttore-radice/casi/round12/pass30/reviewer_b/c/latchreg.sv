// t - clk=2
module t(input clk, input rst_n, input we, input [1:0] wa, ra, input [7:0] d, output [7:0] q); reg [7:0] dq; reg [3:0] we_l; reg [7:0] m[3:0]; wire [3:0] g;
 always @(posedge clk) if(we) dq<=d; genvar i; generate for(i=0;i<4;i=i+1) begin:w always @* if(!clk) we_l[i]=we&&wa==i; assign g[i]=clk&we_l[i]; always @* if(!rst_n) m[i]=0; else if(g[i]) m[i]=dq; end endgenerate assign q=m[ra]; endmodule
