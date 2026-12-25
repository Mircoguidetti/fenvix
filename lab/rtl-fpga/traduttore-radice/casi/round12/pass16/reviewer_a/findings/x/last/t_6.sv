module t_6(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) if (a[3:0] == {2'b1x, 2'b00}) o <= 1; else o <= 2; endmodule
