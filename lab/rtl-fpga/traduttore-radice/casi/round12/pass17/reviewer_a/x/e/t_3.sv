module t_3(input clk, input [2:0] p, input [7:0] d, output logic [31:0] o); always_ff @(posedge clk) o[{p, 3'b0} +: 8] <= d; endmodule
