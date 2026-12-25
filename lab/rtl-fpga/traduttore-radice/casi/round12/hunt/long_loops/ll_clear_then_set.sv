module ll_clear_then_set(input clk, input c, input [6:0] a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:127];
  always_ff @(posedge clk) begin if (c) for (int i = 0; i < 128; i++) m[i] <= 8'(i); m[a] <= d; q <= m[~a]; end
endmodule
