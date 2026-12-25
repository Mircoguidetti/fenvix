module ll_break(input clk, input [99:0] x, output logic [6:0] q, output logic [7:0] n);
  always_ff @(posedge clk) begin n <= n + 1; for (int i = 0; i < 100; i++) begin if (x[i] && i > n[5:0]) begin q <= 7'(i); n <= n + 2; break; end end end
endmodule
