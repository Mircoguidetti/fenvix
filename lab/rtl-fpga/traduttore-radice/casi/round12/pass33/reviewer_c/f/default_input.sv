module s(input clk, input en = 1'b1, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= q + d; endmodule
module t(input clk, input en, input [7:0] d, output [7:0] q); s u(.clk, .en, .d, .q); endmodule
