module os_assert_immediate(input clk, input [7:0] a, output logic [7:0] q, n); initial n = 0; always @(posedge clk) begin assert (a != 3) else n <= n + 1; q <= a; end endmodule
