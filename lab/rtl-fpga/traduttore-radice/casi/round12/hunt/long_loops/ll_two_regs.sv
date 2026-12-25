module ll_two_regs(input clk, input [99:0] x, output logic [15:0] q, r);
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) begin if (x[i]) q <= r + 16'(i); if (!x[i]) r <= q ^ 16'(i); end
endmodule
