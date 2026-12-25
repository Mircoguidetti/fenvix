// a counter of the resets: four supplies that are good at the beginning, five things that may go wrong
module faults(input clk, input [7:0] a, output logic [7:0] o, output [2:0] led, output [2:0] irq);
  logic [5:0] ok = '1;                         // supplies and clocks that are good
  always_ff @(posedge clk) ok <= a[5:0];
  wire vdd_ok = ok[0], io_ok = ok[1], pll_ok = ok[2], ref_ok = ok[3], ext_ok = ok[4], cfg_ok = ok[5];
  wire fault = ^(ok + a[5:0]) | (ok[4] & ~a[4]);
  wire busy  = |(ok & ~a[5:0]) ^ (a[1] & a[2]);
  wire hot   = ^(ok - a[5:0]) | (ok[0] & ~a[0]);
  wire rst_n = vdd_ok & io_ok & pll_ok & ref_ok & ext_ok & cfg_ok & ~fault & ~busy & ~hot;
  always_ff @(negedge rst_n) o <= o + 1;       // how many resets
  assign led = {fault, busy, hot}, irq = {fault & a[3], busy | a[4], hot ^ a[6]};
endmodule
