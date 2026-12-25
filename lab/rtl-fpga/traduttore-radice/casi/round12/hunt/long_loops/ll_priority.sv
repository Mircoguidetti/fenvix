module ll_priority(input clk, input [99:0] x, output logic [6:0] q, output logic v);
  always_ff @(posedge clk) begin v <= 0; for (int i = 99; i >= 0; i--) if (x[i]) begin q <= 7'(i); v <= 1; end end
endmodule
