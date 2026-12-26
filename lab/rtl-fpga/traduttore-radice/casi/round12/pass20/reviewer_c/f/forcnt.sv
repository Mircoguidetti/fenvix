module t_forcnt(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) begin for (int i = 0, j = 7; i < j; i++, j--) begin o[i] <= a[j]; o[j] <= a[i]; end end endmodule
