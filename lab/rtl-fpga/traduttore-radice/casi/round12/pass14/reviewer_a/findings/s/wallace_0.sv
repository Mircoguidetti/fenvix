module t(input clk,input [31:0] a,b,output logic [63:0] p); logic [63:0] s; always_comb begin s=0; for(int i=0;i<32;i++) if(b[i]) s=s+(64'(a)<<i); end always_ff @(posedge clk) p<=s; endmodule
