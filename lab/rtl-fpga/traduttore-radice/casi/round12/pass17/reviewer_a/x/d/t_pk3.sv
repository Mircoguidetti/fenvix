module t_pk3(input clk, input [1:0] q, input [2:0] p, input [7:0] d, output logic [31:0] o); always_ff @(posedge clk) o[8 * (p + q) +: 8] <= d; endmodule
