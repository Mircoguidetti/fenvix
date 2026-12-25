module os_finish(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; always @(posedge clk) begin n <= n + 1; if (n == 20) $finish; end endmodule
