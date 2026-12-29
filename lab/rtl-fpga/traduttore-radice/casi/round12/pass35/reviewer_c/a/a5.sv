module t(input clk, input a, input en, output logic [3:0] q); logic p; wire g = p & en; always @(posedge clk) begin p<=0; if(a) p<=1; end always @(posedge g) q<=q+1; endmodule
