module t_predictor(input clk,rst_n,input [15:0] pc,upc,input u,tk,output logic p);
logic [1:0] c[256]; always_ff @(posedge clk or negedge rst_n) if(!rst_n) for(int i=0;i<256;i++) c[i]<=1; else if (u) begin if (tk&&c[upc[$clog2(256)-1:0]]!=3) c[upc[$clog2(256)-1:0]]<=c[upc[$clog2(256)-1:0]]+1; else if(!tk&&c[upc[$clog2(256)-1:0]]!=0) c[upc[$clog2(256)-1:0]]<=c[upc[$clog2(256)-1:0]]-1; end assign p=c[pc[$clog2(256)-1:0]][1];
endmodule
