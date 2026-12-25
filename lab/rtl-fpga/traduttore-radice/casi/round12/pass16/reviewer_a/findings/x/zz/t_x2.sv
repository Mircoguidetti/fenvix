module t_x2(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) o <= a < 4'b1xxx; endmodule
