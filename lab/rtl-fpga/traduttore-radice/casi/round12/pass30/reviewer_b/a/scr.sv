// t - clk=2
module t(input clk, input rst_n, input en, input [15:0] d, output reg [15:0] q, output reg [15:0] back);
 reg [57:0] s, r; reg [57:0] ns, nr; reg [15:0] o, p; integer i;
 always @* begin ns=s; nr=r; for(i=0;i<16;i=i+1) begin o[i] = d[i]^ns[57]^ns[38]; ns={ns[56:0],o[i]}; p[i]=q[i]^nr[57]^nr[38]; nr={nr[56:0],q[i]}; end end
 always @(posedge clk or negedge rst_n) if(!rst_n) begin s<=58'h3ffffffffffffff; r<=~58'd0; q<=0; back<=0; end else if(en) begin s<=ns; r<=nr; q<=o; back<=p; end
endmodule
