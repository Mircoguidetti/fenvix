module lfsrscr(input clk,rst, input [63:0] d, input v, output logic [65:0] q, output logic [57:0] st);
 always_ff @(posedge clk) if(rst) st<='1; else if(v) begin automatic logic [57:0] s=st; automatic logic [63:0] o; for(int i=0;i<64;i++) begin o[i]=d[i]^s[38]^s[57]; s={s[56:0],o[i]}; end st<=s; q<={o,2'b01}; end
endmodule
