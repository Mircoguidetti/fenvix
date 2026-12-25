module case_295102415(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1, output [0:0] ol2);
 logic [0:0] l0, l1, l2, k; logic en0, en1, en2, s;
 always @* begin y = a; en0 = (e & f); en1 = f; en2 = !e; case ({e, f}) 0: y = l1 + 1; 1: en2 = !e; default: begin en2 = !e; y = l1 + 1; end endcase case ({e, f}) 0: y = l1 + 1; 1: en1 = !e; default: begin en1 = !e; y = l1 + 1; end endcase end
 wire w0 = en0 | e; always_latch if (en0) l0 = (a ^ d);
wire w1 = en1 & (e ^ f); always_latch if (w1) l1 = l0;
wire w2 = en2 ^ e; always_latch if (en2) l2 = l1;
always_ff @(posedge clk) begin k <= k + d; s <= a[0]; end
 assign ol0 = l0; assign ol1 = l1; assign ol2 = l2;
endmodule
