module t(input clk, input a, input [3:0] d, output logic [3:0] q); logic p; always @(posedge clk) begin p<=0; if(a) p<=1; end always @(posedge clk or posedge p) if (p) q<=0; else q<=q+d; endmodule
