module t_2(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) if (a[3:0] == 4'b1x0x) o <= 1; else o <= 2; endmodule
