module t_5(input clk, input a, input [2:0] w, output logic [8:1] o); always_ff @(posedge clk) o[w] <= a; endmodule
