module t(input clk,input [127:0] a,b,output logic [255:0] p); logic [255:0] s; always_comb begin s=0; for(int i=0;i<128;i++) if(b[i]) s=s+(256'(a)<<i); end always_ff @(posedge clk) p<=s; endmodule
