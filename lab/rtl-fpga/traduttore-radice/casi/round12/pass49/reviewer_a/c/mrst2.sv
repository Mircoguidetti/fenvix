module t(input clk, rst_n, test, d, output logic q, output logic [3:0] n);
  wire r = rst_n | test;
  always_ff @(posedge clk or negedge r) if (!r) begin q <= 0; n <= 0; end else begin q <= d ^ clk; n <= n + 1; end
endmodule
