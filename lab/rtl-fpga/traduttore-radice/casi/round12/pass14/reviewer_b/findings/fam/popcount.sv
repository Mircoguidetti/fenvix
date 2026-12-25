module t_popcount(input clk,input [255:0] d,output logic [15:0] q);
logic [15:0] c; always_comb begin c=0; for(int i=0;i<256;i++) c+=d[i]; end always_ff @(posedge clk) q<=c;
endmodule
