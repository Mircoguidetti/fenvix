module s(input clk, input [3:0] a, output logic [3:0] b); always_ff @(posedge clk) b <= a + b; endmodule
module t(input clk, input [15:0] d, output [15:0] o); s u[3:0](clk, d, o); endmodule
