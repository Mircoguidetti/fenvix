module y16(input clk, input [15:0] a, b, output logic [7:0] q);
  logic [15:0] ra, rb; always_ff @(posedge clk) begin ra <= a; rb <= b; end
  for (genvar i = 0; i <= 16; i++) begin : s wire gt, lt; if (i == 0) begin assign gt = 0; assign lt = 0; end else begin assign gt = s[i-1].gt | (~s[i-1].lt & ra[i-1] & ~rb[i-1]); assign lt = s[i-1].lt | (~s[i-1].gt & ~ra[i-1] & rb[i-1]); end end
  always_ff @(posedge s[16].gt) q <= q + 1;
endmodule
