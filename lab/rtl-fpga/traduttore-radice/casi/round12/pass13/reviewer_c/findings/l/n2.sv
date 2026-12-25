module n2s #(parameter EN=1)(input clk, input tie, input [3:0] a, output logic [3:0] q, z);
  wire on = tie & (EN != 0);
  always_ff @(posedge clk or posedge on) if (on) q <= 4'd5; else q <= q + a;
  initial z = on ? 4'd3 : 4'd9;
endmodule
module n2(input clk, input [3:0] a, output [3:0] q, z); n2s u(.clk, .tie(1'b1), .a, .q, .z); endmodule
