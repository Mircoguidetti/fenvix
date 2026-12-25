module l_loopback(input clk, input e, input [3:0] d, output logic [3:0] q, output logic [3:0] r); always_latch if (e) q = d ^ r; always_ff @(posedge clk) r <= q; endmodule
