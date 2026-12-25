module t_rr_arbiter(input clk,input [15:0] r,output logic [15:0] g);
logic [$clog2(16)-1:0] p; always_comb begin g=0; for(int i=0;i<16;i++) begin automatic int j=(p+i)%16; if (r[j]&&g==0) g[j]=1; end end always_ff @(posedge clk) for(int i=0;i<16;i++) if (g[i]) p<=i+1;
endmodule
