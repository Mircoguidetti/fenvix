module t(input clk, input [7:0] d, input [1:0] a,b, output logic [3:0][3:0][7:0] m); always_ff @(posedge clk) m[a+b][b] <= d; endmodule
