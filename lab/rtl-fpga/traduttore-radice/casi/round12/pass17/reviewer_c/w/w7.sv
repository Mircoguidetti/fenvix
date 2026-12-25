module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m, n; always @(posedge clk) begin repeat (100) begin n <= m; m <= d; end y <= n; end endmodule
