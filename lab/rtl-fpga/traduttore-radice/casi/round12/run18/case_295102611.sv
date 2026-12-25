module case_295102611(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1, output [0:0] ol2);
 logic [0:0] l0, l1, l2, k; logic en0, en1, en2, s;
 always @* begin y = l2 + 1; en2 = f; en0 = !e; y = d; if ((e ^ f)) en2 = (e ^ f); else y = l2; case ({e, f}) 0: y = l2; 1: en1 = !e; default: begin en1 = !e; y = l2; end endcase en1 = f; end
 wire w0 = en0 & s; always_latch if (!en0) l0 = (a + d);
wire w1 = en1 & s; always_latch if (en1) l1 = (a ^ d);
wire w2 = en2 & d[0]; always_latch if (en2 & 1'b1) l2 = l1;
always_ff @(posedge clk) begin k <= k + d; s <= a[0]; end
 assign ol0 = l0; assign ol1 = l1; assign ol2 = l2;
endmodule
