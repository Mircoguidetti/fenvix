// Wall-clock time between two cycles, the same in every bench. +T0=n +T1=n; +STOP_AT=n ends a run that has no bench to end it.
module pk_timer (input logic clock);
  import "DPI-C" function longint rp_clock();
  int unsigned n = 0, t0 = 0, t1 = 0, stop_at = 0;
  longint a = 0;
  initial begin void'($value$plusargs("T0=%d", t0)); void'($value$plusargs("T1=%d", t1)); void'($value$plusargs("STOP_AT=%d", stop_at)); end
  always @(posedge clock) begin
    n <= n + 1;
    if (n == t0) a <= rp_clock();
    if (n == t1 && t1 != 0) $display("TIME ns %0d cycles %0d", rp_clock() - a, t1 - t0);
    if (n == stop_at && stop_at != 0) $finish;
  end
endmodule
bind tb pk_timer timer (.clock(clock));
