module t(input clk, input a, output logic [3:0] q); logic p; always @(posedge clk) begin p<=1; p<=0; end always @(posedge p) q<=q+1; endmodule
