module os_assert_pass(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; always @(posedge clk) assert (a[0]) n <= n + 1; else n <= n - 1; endmodule
