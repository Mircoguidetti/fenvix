module t_ze(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) o <= a[2] === 1'bz; endmodule
