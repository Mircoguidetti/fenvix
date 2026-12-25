module ll_last_wins(input clk, input [99:0] x, output logic [15:0] q);
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) if (x[i]) q <= q + 16'(i);
endmodule
