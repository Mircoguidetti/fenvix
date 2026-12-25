module t(input clk, input [3:0] d, output logic [3:0] q, r); always @(posedge clk) q = d; always @(posedge clk) r = q; endmodule
