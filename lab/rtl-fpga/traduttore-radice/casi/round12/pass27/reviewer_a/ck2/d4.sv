module d4(input clka, clkb, rst_n, input [7:0] d, output logic [7:0] q, r);
  parameter GATE = 0; logic en; always_ff @(negedge clka) en <= d[0]; wire g = GATE ? clka & en : clka; wire h = clkb | ~GATE;
  always_ff @(posedge g) q <= d; always_ff @(posedge h) r <= q + d;
endmodule
