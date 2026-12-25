module t(input clk, f, a, d, output logic y, output ol0, ol1);
 logic l0, l1, en0, en1;
 always @* begin en0 = a & d; en1 = d; y = l1; if (f) en0 = 1'b0; end
 always_latch if (en0) l0 = d;
 always_latch if (en1) l1 = l0;
 assign ol0 = l0, ol1 = l1;
endmodule
