module os_assume(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; always @(posedge clk) assume (a[2]) else n <= n + 1; endmodule
