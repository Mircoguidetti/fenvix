module t(input clk, input [31:0] a, b, output logic [31:0] q, r);
  logic [31:0] qq; logic [32:0] rr; always_comb begin rr = 0; qq = 0; for (int i = 31; i >= 0; i--) begin rr = {rr[31:0], a[i]}; if (rr >= {1'b0, b}) begin rr = rr - {1'b0, b}; qq[i] = 1; end end end
  always_ff @(posedge clk) begin q <= qq; r <= rr[31:0]; end
endmodule
