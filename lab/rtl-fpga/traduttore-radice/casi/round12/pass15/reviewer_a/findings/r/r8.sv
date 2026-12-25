module t(input clk, e, a, d, output logic y, output ol0, ol1);
 logic l0, l1, en0, en1;
 always_comb begin
  y = 1'b1; en0 = 1'b0; en1 = d;
  if (a) en0 = d;
  if (e) begin en0 = 1'b0; y = l1; end
 end
 always_latch if (en0) l0 = d;
 always_latch if (en1) l1 = l0;
 assign ol0 = l0, ol1 = l1;
endmodule
