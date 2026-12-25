module ll_swap(input clk, input [99:0] x, output logic [7:0] a, b);
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) if (x[i]) begin a <= b + 1; b <= a - 8'(i); end
endmodule
