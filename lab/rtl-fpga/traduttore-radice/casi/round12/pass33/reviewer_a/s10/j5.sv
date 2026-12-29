module t(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] r = q + 1; logic [7:0] q = 5; always_ff @(posedge clk) begin r <= r + a; q <= q ^ a; y <= r + q; end endmodule
