module z32(input clk, input [31:0] a, b, output logic [7:0] q);
  logic [31:0] ra, rb; always_ff @(posedge clk) begin ra <= a; rb <= b; end
  for (genvar i = 0; i <= 32; i++) begin : s wire gt, lt; if (i == 0) begin assign gt = 0; assign lt = 0; end else begin assign gt = s[i-1].gt | (~s[i-1].lt & ra[i-1] & ~rb[i-1]); assign lt = s[i-1].lt | (~s[i-1].gt & ~ra[i-1] & rb[i-1]); end end
  logic en; always_latch if (~clk) en = s[32].gt; wire gclk = clk & en; always_ff @(posedge gclk) q <= q + 1;
endmodule
