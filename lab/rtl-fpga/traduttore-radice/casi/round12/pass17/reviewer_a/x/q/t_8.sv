module t_8(input clk, input a, input [2:0] w, output logic [7:4] o); always_ff @(posedge clk) o[w] <= a; endmodule
