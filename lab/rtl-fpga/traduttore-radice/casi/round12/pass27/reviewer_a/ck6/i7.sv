module i7(input clk, c2, rst, input [7:0] d, output logic [7:0] q, r, s); logic e1 = 0; wire ck = clk & e1; always_ff @(posedge ck) q <= d; always_ff @(posedge c2) r <= q; assign s = r; endmodule
