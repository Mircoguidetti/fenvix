module sr2(input clk,input ce,we,input [9:0] a,input [63:0] d,input [7:0] be,output logic [63:0] q);
 logic [63:0] m[1024]; always_ff @(posedge clk) if(ce) begin if(we) for(int i=0;i<8;i++) if(be[i]) m[a][8*i+:8]<=d[8*i+:8]; q<=m[a]; end
endmodule
