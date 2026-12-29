module t(input clk, input [3:0] a, input [1:0] i, j, output logic [3:0] y); logic [3:0] r; wire [3:0] n = r + 1; always @(posedge clk) begin if (n == a) r = 0; else r = n; y <= r; end endmodule
