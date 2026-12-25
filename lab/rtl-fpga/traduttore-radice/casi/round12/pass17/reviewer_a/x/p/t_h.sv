module t_h(input clk, input [7:0] a, output logic [1:8] o); always_ff @(posedge clk) for (int i = 0; i < 8; i++) o[i] <= a[i]; endmodule
