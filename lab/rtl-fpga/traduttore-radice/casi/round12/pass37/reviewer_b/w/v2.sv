module v2(input ca,cb,input en,input [3:0] wa,ra,input we,input [31:0] d,input [15:0] x,y,output logic [31:0] q,output logic hit,output logic [15:0] c);
 logic l; always_latch if(!ca) l=en; wire g=ca&l; logic [31:0] m[16];
 always_ff @(posedge g) if(we) m[wa]<=d;
 always_ff @(posedge cb) q<=m[ra];
 always_ff @(posedge ca) begin hit<=x==y+c; c<= x>y ? c+x : c-1; end
endmodule
