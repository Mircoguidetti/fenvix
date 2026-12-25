module io_loop_sum(input clk, input we, input [1:0] a, input [7:0] d, output logic [31:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) begin automatic logic [31:0] t = 0; if (we) m[a] <= d; for (int i = 0; i < 4; i++) t = t - m[i]; q <= t >> 2; end
endmodule
