module t(input clk, input [5:0] d, output logic [31:0] o, p, q); always_ff @(posedge clk) begin o <= 32'h80000001 >> d; p <= $signed(32'h80000001) >>> d; q <= 1 << d; end endmodule
