module s(input logic e = 1'b1, input [3:0] d, input clk, output logic [3:0] q); logic l; always_latch if (!clk) l = e; always_ff @(posedge l) q <= q + d; endmodule
module t(input clk, input [1:0] a, input b, input [3:0] d, output [3:0] q, output logic [3:0] r); logic w; always_ff @(posedge clk or negedge b) if (!b) w <= 0; else w <= a[0];
 s u(.e(w), .d, .clk, .q);  assign r = 0;
endmodule
