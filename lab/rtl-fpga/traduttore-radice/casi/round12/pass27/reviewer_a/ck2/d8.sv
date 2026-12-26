module d8(input clka, clkb, en, input [7:0] d, output logic [7:0] q, r, output o);
  logic en2 = 0; always_ff @(posedge clkb) en2 <= 0; wire g = clka & en2; always_ff @(posedge g) q <= d; always_ff @(posedge clkb) r <= d; assign o = g;
endmodule
