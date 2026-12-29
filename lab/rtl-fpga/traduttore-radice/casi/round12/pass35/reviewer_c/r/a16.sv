module t(input clk, input [3:0] a, output logic [3:0] y); integer n; initial n = 0; always @(posedge clk) begin n = n + 1; if (n > 5) begin n = 0; y <= a; end end endmodule
