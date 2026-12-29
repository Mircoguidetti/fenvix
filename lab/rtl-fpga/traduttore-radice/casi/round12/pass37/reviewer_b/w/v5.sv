module v5(input clk,rst,input [3:0] wa,ra,input we,input [31:0] d,input [15:0] x,y,input [7:0] k,output logic [31:0] q,output logic hit,output logic [15:0] c,output logic [7:0] sum,output logic [31:0] h);
 logic d2; always_ff @(posedge clk or posedge rst) if(rst) d2<=0; else d2<=~d2; logic [31:0] m[16];
 always_ff @(posedge clk) if(we) m[wa]<=d;
 always_ff @(posedge clk) q<=m[ra];
 always_ff @(posedge clk) begin hit<=x==y && d!=32'hDEADBEEF; c<= x*y==32'h51 ? c+x : c-1; sum<=d[7:0]+d[15:8]+d[23:16]+d[31:24]+k; h<={h[30:0],1'b0}^(h[31]?32'h04C11DB7:0)^d; end
endmodule
