module p01_pk2d_reg_dyn(input clk, input [7:0] a, input [1:0] i, output logic [7:0] q); logic [3:0][7:0] r; always_ff @(posedge clk) begin r[i] <= a; q <= r[a[1:0]]; end endmodule
