module t_x3(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) if (a & 4'bx000) o <= 1; else o <= 0; endmodule
