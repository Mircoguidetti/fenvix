module t(input clk, input [3:0] c, input d, output logic q); always @(posedge c) q <= d; endmodule
