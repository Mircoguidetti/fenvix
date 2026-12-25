module t(input clk, e, f, a, d, output logic y, output ol0, ol1);
 logic l0, l1, en0, en1;
 always @* begin
  y = 1'b1; en0 = 1'b0; en1 = d;
  if (a) en0 = d;
  case ({e, f}) 0: y = l1; 1: en0 = 1'b0; default: begin en0 = 1'b0; y = l1; end endcase
 end
 always_latch if (en0) l0 = d;
 always_latch if (en1) l1 = l0;
 assign ol0 = l0, ol1 = l1;
endmodule
