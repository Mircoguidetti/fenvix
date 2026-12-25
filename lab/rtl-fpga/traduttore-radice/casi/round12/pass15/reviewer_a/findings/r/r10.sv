module t(input clk, f, a, d, output logic y, output ol0);
 logic l0, en0;
 always_comb begin en0 = a; if (d) y = l0; else begin y = 0; en0 = f; end if (f) y = l0; end
 always_latch if (en0) l0 = d;
 assign ol0 = l0;
endmodule
