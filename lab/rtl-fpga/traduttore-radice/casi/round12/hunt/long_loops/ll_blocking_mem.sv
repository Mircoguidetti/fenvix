module ll_blocking_mem(input clk, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:99];
  always_ff @(posedge clk) begin for (int i = 99; i > 0; i--) m[i] = m[i - 1]; m[0] = d; q <= m[99] + m[7]; end
endmodule
