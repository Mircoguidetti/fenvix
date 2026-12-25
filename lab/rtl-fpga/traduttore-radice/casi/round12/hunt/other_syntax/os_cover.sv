module os_cover(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; cover property (@(posedge clk) a[0]) n <= n + 1; endmodule
