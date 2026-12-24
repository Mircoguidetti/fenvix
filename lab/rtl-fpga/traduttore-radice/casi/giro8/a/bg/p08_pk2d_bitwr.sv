module p08_pk2d_bitwr(input clk, input e, input [7:0] a, input [1:0] i, output logic [7:0] q); logic [3:0][7:0] r; always_ff @(posedge clk) begin r[i][a[2:0]] <= e; q <= r[a[4:3]]; end endmodule
