module case_295102865(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1, output [0:0] ol2);
 logic [0:0] l0, l1, l2, k; logic en0, en1, en2, s;
 always_comb begin y = d; en0 = 1'b0; en1 = d[0]; en2 = (e ^ f); case ({e, f}) 0: y = l1 + 1; 1: en0 = !e; default: begin en0 = !e; y = l1 + 1; end endcase case ({e, f}) 0: y = l2 + 1; 1: en1 = a[0]; default: begin en1 = a[0]; y = l2 + 1; end endcase end
 wire w0 = en0 & (e & f); always_latch if (en0 & f) l0 = a;
wire w1 = en1 ^ s; always_latch if (en1) l1 = l0;
wire w2 = en2 ^ (e ^ f); always_latch if (!en2) l2 = l1;
always_ff @(posedge clk) begin k <= k + a; s <= (e ^ f); end
 assign ol0 = l0; assign ol1 = l1; assign ol2 = l2;
endmodule
