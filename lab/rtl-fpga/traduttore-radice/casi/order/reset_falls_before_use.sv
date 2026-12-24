// the signal that starts the second process is written with = by the first one: it may fall in the same tick, before the second process runs
module reset_falls_before_use(input clk, input sel, output reg q);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg start = 0; always @(posedge half) start = sel;
  initial q = 0;
  always @(posedge start) q <= start;
endmodule
