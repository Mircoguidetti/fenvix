module t(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) begin if (d == 15) $finish; q <= q + d; end endmodule
