module t_pk(input clk, input [1:0] q, input [2:0] p, input [7:0] d, output logic [3:0][7:0] o); always_ff @(posedge clk) o[p + q] <= d; endmodule
