module ll_read_after(input clk, input [99:0] x, output logic [15:0] q, output logic [15:0] t);
  always_ff @(posedge clk) begin automatic logic [15:0] s = 0; for (int i = 0; i < 100; i++) begin s = s + q; q <= s ^ 16'(x[i]); end t <= s; end
endmodule
