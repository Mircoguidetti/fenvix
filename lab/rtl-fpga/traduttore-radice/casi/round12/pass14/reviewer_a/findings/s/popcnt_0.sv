module t(input clk,input [255:0] r,output logic [15:0] g); logic [15:0] c; always_comb begin c=0; for(int i=0;i<256;i++) c+=16'(r[i]); end always_ff @(posedge clk) g<=c; endmodule
