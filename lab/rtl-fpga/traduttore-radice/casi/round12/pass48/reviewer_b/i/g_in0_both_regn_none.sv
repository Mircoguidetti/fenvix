module s(input logic e = 1'b0, input [3:0] d, input clk, output logic [3:0] q); always_ff @(posedge clk or negedge e) if (!e) q <= 4'd3; else q <= q + d; endmodule
module t(input clk, input [1:0] a, input b, input [3:0] d, output [3:0] q, output logic [3:0] r); logic w; always_ff @(negedge clk) w <= ~a[0];
 s u(.e(w), .d, .clk, .q);  assign r = 0;
endmodule
