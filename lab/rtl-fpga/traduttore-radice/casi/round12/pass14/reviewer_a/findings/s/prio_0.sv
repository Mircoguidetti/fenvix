module t(input clk,input [63:0] r,output logic [63:0] g); logic [63:0] c; always_comb begin c=0; for(int i=0;i<64;i++) if(r[i]) begin c[i]=1; break; end end always_ff @(posedge clk) g<=c; endmodule
