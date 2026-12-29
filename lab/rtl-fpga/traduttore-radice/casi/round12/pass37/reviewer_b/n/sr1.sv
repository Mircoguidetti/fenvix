module sr1(input clk,input ce,we,input [13:0] a,input [255:0] d,input [31:0] be,output logic [255:0] q);
 logic [255:0] m[16384]; always_ff @(posedge clk) if(ce) begin if(we) for(int i=0;i<32;i++) if(be[i]) m[a][8*i+:8]<=d[8*i+:8]; q<=m[a]; end
endmodule
