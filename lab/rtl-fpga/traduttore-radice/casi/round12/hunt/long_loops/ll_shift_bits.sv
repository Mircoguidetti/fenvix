module ll_shift_bits(input clk, input d, output logic [99:0] q);
  always_ff @(posedge clk) begin for (int i = 1; i < 100; i++) q[i] <= q[i - 1]; q[0] <= d; end
endmodule
