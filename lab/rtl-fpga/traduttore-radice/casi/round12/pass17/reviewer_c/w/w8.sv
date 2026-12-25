module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m, n; task tk; begin n <= m; m <= d; end endtask always @(posedge clk) begin repeat (100) tk; y <= n; end endmodule
