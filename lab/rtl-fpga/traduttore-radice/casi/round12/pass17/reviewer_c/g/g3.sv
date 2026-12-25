module t(input clk, input d, e, output logic [3:0] q); logic en; wire g = clk & en; always @(posedge clk) en <= e; always @(posedge g) q <= q + 1; endmodule
