module os_assert_property(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; assert property (@(posedge clk) a[0]) n <= n + 1; else n <= n + 3; endmodule
