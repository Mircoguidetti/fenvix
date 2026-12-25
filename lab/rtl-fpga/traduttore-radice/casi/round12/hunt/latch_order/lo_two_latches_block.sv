module lo_two_latches_block(input clk, input e, f, input [7:0] a, d, output logic [7:0] l, k); always_latch begin if (e) l = d; if (f) k = l + a; end endmodule
