module k_inv(input clk, input [7:0] d, output logic [7:0] r, s); wire n = ~clk; wire nn = ~n; always_ff @(posedge n) r <= d; always_ff @(posedge nn) s <= r; endmodule
