module nba_in_loop_shift(input clk, input d, output logic [7:0] q, output logic [7:0] b);
  always_ff @(posedge clk) begin for (int i = 7; i > 0; i--) q[i] <= q[i-1]; q[0] <= d; for (int i = 7; i > 0; i--) b[i] = b[i-1]; b[0] = d; end
endmodule
