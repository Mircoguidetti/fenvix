module case_295102626(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1, output [0:0] ol2);
 logic [0:0] l0, l1, l2, k; logic en0, en1, en2, s;
 always_comb begin y = (a + d); en0 = d[0]; en1 = d[0]; en2 = 1'b0; if (1'b1) begin y = l0 + 1; en2 = (e & f); end case ({e, f}) 0: y = l1; 1: en0 = !e; default: begin en0 = !e; y = l1; end endcase case ({e, f}) 0: y = l1 + 1; 1: en0 = s; default: begin en0 = s; y = l1 + 1; end endcase end
 wire w0 = en0 ^ e; always_latch if (!en0) l0 = d;
wire w1 = en1 & e; always_latch if (en1) l1 = d;
wire w2 = en2 ^ d[0]; always_latch if (en2) l2 = k;
always_ff @(posedge clk) begin k <= y; s <= s; end
 assign ol0 = l0; assign ol1 = l1; assign ol2 = l2;
endmodule
