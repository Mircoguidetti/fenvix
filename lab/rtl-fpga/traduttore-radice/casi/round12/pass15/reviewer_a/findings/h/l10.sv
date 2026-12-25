module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); logic [7:0] q; always @(posedge f) q <= d; always @(posedge clk) o <= q; endmodule
