module t_6(input clk, input [7:0] a, input [1:0] w, output logic [4:1][7:0] o); always_ff @(posedge clk) o[w] <= a; endmodule
