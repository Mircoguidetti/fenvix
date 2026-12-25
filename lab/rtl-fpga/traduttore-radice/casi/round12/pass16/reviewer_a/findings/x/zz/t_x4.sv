module t_x4(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) o <= (a == 4'b1x00) | a[0]; endmodule
