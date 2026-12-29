module t(input clk, input [3:0] d, output logic [3:0] q, output logic s); always_ff @(posedge clk) begin assert (d != 3) s <= ~s; else q <= q + 1; end endmodule
