module t_tr4(input clk, input [7:0] a, output logic [3:0] o); wire [3:0] n = 12; wire [15:0] k = 16'hffff; always_ff @(posedge clk) if (a[0]) o <= k[n +: 8] + 1; endmodule
