module t(input clk, input a, output logic [3:0] q); logic p; always @(posedge clk) begin p<=0; if(a) p<=1; end logic r; always_latch if (p) r = a; always @(posedge clk) q <= q + r; endmodule
