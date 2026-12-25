module t(input clk, input [7:0] d, output logic [7:0] q); logic s; always_comb s = 1'b1; always_ff @(posedge clk or posedge s) if (s) q <= 8'h3; else q <= d; endmodule
