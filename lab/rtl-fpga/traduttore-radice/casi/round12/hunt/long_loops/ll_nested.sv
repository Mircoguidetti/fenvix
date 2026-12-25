module ll_nested(input clk, input [255:0] x, output logic [15:0] q, r);
  always_ff @(posedge clk) for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) begin if (x[i * 16 + j]) q[i] <= q[j]; r <= r + q; end
endmodule
