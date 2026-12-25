module t(input clk, input [7:0] d, input [2:0] a, output logic [7:0] m[8]); always @(posedge clk) m[a+1] += d; endmodule
