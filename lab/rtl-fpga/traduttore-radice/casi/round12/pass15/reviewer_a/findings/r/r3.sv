module t(input clk, f, a, d, output logic y, output ol0);
 logic l0, en0;
 always @* begin en0 = d; if (a) y = l0; else y = 1; if (f) en0 = 0; end
 always_latch if (en0) l0 = d;
 assign ol0 = l0;
endmodule
