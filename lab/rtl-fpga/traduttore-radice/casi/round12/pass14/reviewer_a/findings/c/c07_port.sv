module s(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q<=d; endmodule
module t(input clk, input [7:0] d, input [1:0] a, output logic [7:0] m[4]); always_ff @(posedge clk) for (int i=0;i<4;i++) if (i>a) m[a+i] <= d+i; endmodule
