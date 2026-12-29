module t(input clk, input a, output logic [3:0] q); logic p; wire g = ~p; always @(posedge clk) begin p<=0; if(a) p<=1; end always @(negedge g) q<=q+1; endmodule
