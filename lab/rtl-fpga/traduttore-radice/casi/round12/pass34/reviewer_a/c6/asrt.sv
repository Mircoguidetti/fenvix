module t(input clk, input [3:0] d, output logic [3:0] q); logic seen; always_ff @(posedge clk) begin assert (d != 3) else seen <= 1; q <= q + d + seen; end endmodule
