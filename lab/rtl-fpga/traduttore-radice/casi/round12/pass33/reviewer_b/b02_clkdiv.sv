module t(input clk, rst_n, input [2:0] div, input [7:0] d, output logic cdiv, output logic [7:0] q, q2, output logic [3:0] n);
  logic [2:0] c; logic half; always_ff @(posedge clk, negedge rst_n) if (!rst_n) begin c <= 0; half <= 0; end else if (c >= div) begin c <= 0; half <= ~half; end else c <= c + 1;
  logic sel_a, sel_b; always_ff @(negedge clk or negedge rst_n) if (!rst_n) {sel_a, sel_b} <= 2'b01; else {sel_a, sel_b} <= div == 0 ? 2'b10 : 2'b01;
  assign cdiv = (clk & sel_a) | (half & sel_b);
  always_ff @(posedge cdiv or negedge rst_n) if (!rst_n) begin q <= 0; n <= '1; end else begin q <= d + q; n <= n - 1; end
  always_ff @(posedge half) q2 <= q ^ d;
endmodule
