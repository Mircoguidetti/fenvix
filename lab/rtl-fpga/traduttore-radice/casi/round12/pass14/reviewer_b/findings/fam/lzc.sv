module t_lzc(input clk,input [255:0] d,output logic [15:0] q);
logic [15:0] c; logic f; always_comb begin c=0; f=0; for(int i=255;i>=0;i--) if (!f) begin if (d[i]) f=1; else c=c+1; end end always_ff @(posedge clk) q<=c;
endmodule
