module ll_two_clocks(input clk, clk2, input [99:0] x, output logic [7:0] a, b);
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) if (x[i]) a <= b + 8'(i);
  always_ff @(posedge clk2) for (int i = 0; i < 100; i++) if (!x[i]) b <= a ^ b ^ 8'(i);
endmodule
