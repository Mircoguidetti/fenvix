module s(input logic e = 1'b0, input [3:0] d, input clk, output logic [3:0] q); always @(e) q <= q + d; endmodule
module t(input clk, input [1:0] a, input b, input [3:0] d, output [3:0] q); logic w; always_ff @(posedge clk) w <= a[0];
 s u(.e(w & b), .d, .clk, .q); endmodule
