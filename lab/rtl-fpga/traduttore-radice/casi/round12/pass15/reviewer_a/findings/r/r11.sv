module t(input clk, e, f, input [7:0] a, output logic [7:0] y, output [7:0] ol0);
 logic [7:0] l0; logic en0;
 always_comb begin
  y = 0; en0 = e ^ f;
  case ({e, f})
   0: y = l0;
   1: en0 = f;
   default: begin en0 = f; y = l0; end
  endcase
 end
 always_latch if (en0 & !e) l0 = a;
 assign ol0 = l0;
endmodule
