module t(input clk,input [63:0] a,b,output logic [127:0] p); logic [127:0] s; always_comb begin s=0; for(int i=0;i<64;i++) if(b[i]) s=s+(128'(a)<<i); end always_ff @(posedge clk) p<=s; endmodule
