module t(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1);
 logic [0:0] l0, l1, k; logic en0, en1, s;
 always_comb begin y = a; en0 = 1'b1; en1 = !e; if (a[0]) begin y = l0; en0 = (e ^ f); end y = l1; case ({e, f}) 0: y = l1 + 1; 1: en1 = 1'b1; default: begin en1 = 1'b1; y = l1 + 1; end endcase end
 wire w0 = en0 & (e & f); always_latch if (en0 & 1'b1) l0 = (a ^ d);
wire w1 = en1 & f; always_latch if (w1) l1 = (a + d);
always_ff @(posedge clk) begin k <= k + d; s <= a[0]; end
 assign ol0 = l0; assign ol1 = l1;
endmodule
