module t(input clk, e, a, input [7:0] d, input v, output logic [7:0] y, ol0);
 logic [7:0] l0; logic en0;
 always_comb begin
  y = 0; en0 = 1'b0;
  if (a) en0 = v;
  if (e) begin en0 = 1'b0; y = l0; end
 end
 always_latch if (en0) l0 = d;
 assign ol0 = l0;
endmodule
