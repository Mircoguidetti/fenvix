module t_s4(input clk, input [4:0] i, input [7:0] d, output logic [31:0] v); always_ff @(posedge clk) v[i +: 8] <= d; endmodule
