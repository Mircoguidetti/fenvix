module t(input clk, input [1:0] i, input [2:0] j, k, input [7:0] d, output logic [15:0] o); always_ff @(posedge clk) o[i*16 + j + k] <= d[0]; endmodule
