module jumps(input clk, input [7:0] d, input [7:0] e, output reg [3:0] n, output reg [3:0] m, output reg [7:0] y);
  always @(posedge clk) begin : top n = 0; for (int i = 0; i < 8; i++) begin if (d[i]) continue; if (e[i]) break; n = n + 1; if (n == 5) disable top; end m <= n; for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) begin if (d[i] & e[j]) break; y[i + j] <= d[j]; end end
endmodule
