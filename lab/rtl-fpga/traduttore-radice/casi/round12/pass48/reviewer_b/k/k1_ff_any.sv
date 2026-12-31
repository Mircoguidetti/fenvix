module s(input logic e = 1'b1, input [3:0] d, input clk, output logic [3:0] q); always @(e) q <= q + d; endmodule
module t(input clk, input [1:0] a, input b, input [3:0] d, output [3:0] q); logic [1:0] w; always_ff @(posedge clk) w <= a;
 s u(.e(w[0]), .d, .clk, .q); endmodule
