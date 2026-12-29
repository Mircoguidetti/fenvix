module v3(input clk,rst,input [3:0] wa,ra,input we,input [31:0] d,input [15:0] x,y,output logic [31:0] q,output logic hit,output logic [15:0] c);
 logic d2; always_ff @(posedge clk or posedge rst) if(rst) d2<=0; else d2<=~d2; logic [31:0] m[16];
 always_ff @(posedge d2) if(we) m[wa]<=d;
 always_ff @(posedge clk) q<=m[ra];
 always_ff @(posedge clk) begin hit<=x==y+c; c<= x>y ? c+x : c-1; end
endmodule
