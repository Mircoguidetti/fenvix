module t(input clk, input a, output logic [3:0] q); logic p; always @(posedge clk) p<=0; always @(posedge clk) if(a) p<=1; always @(posedge p) q<=q+1; endmodule
