module p09_pk2d_3b(input clk, input e, input [2:0] a, input [1:0] i, output logic [2:0] q); logic [3:0][2:0] r; always_ff @(posedge clk) begin if (e) r[i] <= a; q <= r[a[1:0]]; end endmodule
