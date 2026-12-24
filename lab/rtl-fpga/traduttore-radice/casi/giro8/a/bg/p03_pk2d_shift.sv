module p03_pk2d_shift(input clk, input [7:0] a, output logic [7:0] q); logic [3:0][7:0] r; always_ff @(posedge clk) r <= {r[2:0], a}; assign q = r[3]; endmodule
