module case_295101381(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1, output [0:0] ol2);
 logic [0:0] l0, l1, l2, k; logic en0, en1, en2, s;
 always_comb begin en2 = (e ^ f); en1 = s; y = (a ^ d); case ({e, f}) 0: y = l1; 1: en0 = e; default: begin en0 = e; y = l1; end endcase case ({e, f}) 0: y = l1 + 1; 1: en1 = !e; default: begin en1 = !e; y = l1 + 1; end endcase en0 = (e & f); end
 wire w0 = en0 & d[0]; always_latch if (w0) l0 = (a ^ d);
wire w1 = en1 | f; always_latch if (en1) l1 = l0;
wire w2 = en2 | s; always_latch if (!en2) l2 = l1;
always_ff @(posedge clk) begin k <= k + a; s <= a[0]; end
 assign ol0 = l0; assign ol1 = l1; assign ol2 = l2;
endmodule
