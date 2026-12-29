module sh40(input clk, input d, output logic [39:0] q);
  always_ff @(posedge clk) begin for (int i = 1; i < 40; i++) q[i] <= q[i - 1]; q[0] <= d; end
endmodule
