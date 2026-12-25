module s(input [7:0] i, output logic [7:0] o); initial o = i; endmodule
module t(input clk, input [7:0] d, output logic [7:0] q); wire [7:0] w; s u(8'h7 + 8'h1, w); always_ff @(posedge clk) q <= w + d; endmodule
