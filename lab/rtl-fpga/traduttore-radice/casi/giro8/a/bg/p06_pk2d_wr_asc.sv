module p06_pk2d_wr_asc(input clk, input e, input [7:0] a, input [1:0] i, output logic [7:0] q); logic [0:3][7:0] r; always_ff @(posedge clk) begin if (e) r[i] <= a; q <= r[a[2:1]]; end endmodule
