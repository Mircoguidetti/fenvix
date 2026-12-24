module p05_pk2d_wire(input clk, input [31:0] a, input [1:0] i, output logic [7:0] q); logic [3:0][7:0] r; assign r = a; always_ff @(posedge clk) q <= r[i] ^ r[3][7:0]; endmodule
