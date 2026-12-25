module t(input clk, f, a, d, output logic y, output ol0, ol1);
 logic l0, l1, en0, en1;
 always @* begin y = l1; en0 = a; en1 = d; if (f) en0 = 1'b0; end
 always_latch if (en0) l0 = d;
 always_latch if (en1) l1 = l0;
 assign ol0 = l0, ol1 = l1;
endmodule
