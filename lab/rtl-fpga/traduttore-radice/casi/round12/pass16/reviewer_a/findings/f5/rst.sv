// the reset of a block, made from the status bits of the chip; `fault` and `busy` are also outputs
module t(input clk, input [7:0] a, output logic [7:0] o, output fault, busy, irq, idle, output [1:0] led);
  logic [3:0] ok = 4'hf;                       // supplies and clocks that are good
  always_ff @(posedge clk) ok <= a[3:0];
  wire vdd_ok = ok[0], pll_ok = ok[1], ext_ok = ok[2], cfg_ok = ok[3];
  assign fault = ^(ok + a[3:0]) | (ok[0] & ~a[0]);
  assign busy  = |(ok & ~a[3:0]) ^ (a[1] & a[2]);
  assign irq = fault ^ busy, idle = ~(fault | busy), led = {fault & a[4], busy | a[5]};
  wire rst_n = vdd_ok & pll_ok & ext_ok & cfg_ok & ~fault & ~busy;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) o <= 8'h55; else o <= a;
endmodule
