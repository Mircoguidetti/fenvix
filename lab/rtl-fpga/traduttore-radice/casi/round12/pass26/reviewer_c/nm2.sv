module nm2(input fnx_every_tick, input level, input [7:0] a, output logic [7:0] q, output logic [7:0] \~sense0 , \q~was );
logic l; always_latch if (!fnx_every_tick) l = level; wire g = l & fnx_every_tick; always @(posedge g) q <= q + a; always @(negedge fnx_every_tick) \~sense0 <= q; always @(posedge level) \q~was <= \q~was + 1;
endmodule
