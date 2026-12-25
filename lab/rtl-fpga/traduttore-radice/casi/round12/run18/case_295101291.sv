module case_295101291(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1);
 logic [0:0] l0, l1, k; logic en0, en1, s;
 always_comb begin y = (a + d); en0 = d[0]; en1 = (e ^ f); if (a[0]) en0 = 1'b0; else y = l0 + 1; case ({e, f}) 0: y = l1; 1: en1 = d[0]; default: begin en1 = d[0]; y = l1; end endcase if (a[0]) begin y = l0 + 1; en1 = e; end end
 wire w0 = en0 ^ 1'b0; always_latch if (w0) l0 = (a ^ d);
wire w1 = en1 ^ d[0]; always_latch if (en1) l1 = a;
always_ff @(posedge clk) begin k <= k + d; s <= a[0]; end
 assign ol0 = l0; assign ol1 = l1;
endmodule
