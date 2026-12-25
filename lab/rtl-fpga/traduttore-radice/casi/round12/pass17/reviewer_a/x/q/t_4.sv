module t_4(input clk, input a, input [1:0] w, output logic [4:1] o); always_ff @(posedge clk) o[w] <= a; endmodule
